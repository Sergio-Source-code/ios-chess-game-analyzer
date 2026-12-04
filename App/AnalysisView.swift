import SwiftUI

struct AnalysisView: View {
    @State private var model: GameModel

    init(game: HistoricGame) {
        _model = State(initialValue: GameModel(game: game))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                players
                HStack(alignment: .center, spacing: 8) {
                    EvalBar(eval: model.evalNow)
                        .frame(maxHeight: .infinity)
                    BoardView(model: model)
                }
                .aspectRatio(1.04, contentMode: .fit)
                MaterialRow(board: model.board)
                commentary
                controls
                EvalChart(model: model)
                legend
                moveList
            }
            .padding(16)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(model.game.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Toggle("Move arrows", isOn: $model.showArrows)
                    Toggle("Best-move arrows", isOn: $model.showBest)
                    Button("Flip board", systemImage: "arrow.up.arrow.down") { model.flipped.toggle() }
                } label: { Image(systemName: "slider.horizontal.3") }
            }
        }
        .onDisappear { model.stop() }
        .preferredColorScheme(.dark)
    }

    private var players: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Label(model.game.white, systemImage: "circle")
                Label(model.game.black, systemImage: "circle.fill")
            }
            .font(.system(.footnote, design: .rounded, weight: .semibold))
            .lineLimit(1)
            Spacer()
            Text(model.game.result)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(Theme.gold)
        }
        .card()
    }

    private var commentary: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let p = model.current {
                HStack(spacing: 8) {
                    Image(systemName: p.quality.symbol)
                        .font(.footnote.weight(.bold))
                        .frame(width: 26, height: 26)
                        .background(p.quality.color, in: Circle())
                        .foregroundStyle(.white)
                    Text("\((model.index + 1) / 2). \(model.index % 2 == 0 ? "... " : "")\(p.san)")
                        .font(.system(.headline, design: .rounded))
                    Text(p.quality.label)
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(p.quality.color.opacity(0.25), in: Capsule())
                        .foregroundStyle(p.quality.color)
                    Spacer()
                }
                Text(p.note.isEmpty ? "A natural developing move that keeps the position balanced." : p.note)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if p.best != nil {
                    Label("Green arrow shows the stronger move", systemImage: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.good)
                }
            } else {
                Text(model.game.blurb)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .animation(.spring(duration: 0.3), value: model.index)
    }

    private var controls: some View {
        HStack(spacing: 10) {
            ctl("backward.end.fill") { model.go(0) }
            ctl("star.leadinghalf.filled") { model.prevKeyMoment() }
            ctl("chevron.left") { model.prev() }
            Button { model.togglePlay() } label: {
                Image(systemName: model.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Theme.goldGradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            ctl("chevron.right") { model.next() }
            ctl("star.leadinghalf.filled") { model.nextKeyMoment() }
            ctl("forward.end.fill") { model.go(model.plies.count) }
        }
        .sensoryFeedback(.selection, trigger: model.index)
    }

    private func ctl(_ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var legend: some View {
        let items: [MoveQuality] = [.brilliant, .good, .inaccuracy, .mistake, .blunder]
        return HStack(spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { (_, q) in
                HStack(spacing: 4) {
                    Circle().fill(q.color).frame(width: 8, height: 8)
                    Text(q.label).font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var moveList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Moves", systemImage: "list.number")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
            let pairs: [Int] = Array(stride(from: 0, to: model.plies.count, by: 2))
            ForEach(pairs, id: \.self) { i in
                HStack(spacing: 8) {
                    Text("\(i / 2 + 1).")
                        .font(.system(.footnote, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 30, alignment: .leading)
                    moveChip(i)
                    if i + 1 < model.plies.count { moveChip(i + 1) }
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func moveChip(_ i: Int) -> some View {
        let p = model.plies[i]
        let selected = model.index == i + 1
        return Button { model.go(i + 1) } label: {
            HStack(spacing: 4) {
                if p.quality != .normal { Circle().fill(p.quality.color).frame(width: 6, height: 6) }
                Text(p.san).font(.system(.footnote, design: .rounded, weight: .semibold))
            }
            .padding(.horizontal, 10).padding(.vertical, 7)
            .frame(minWidth: 70, minHeight: 34, alignment: .leading)
            .background(selected ? Theme.gold.opacity(0.35) : Color.white.opacity(0.06),
                        in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .foregroundStyle(.white)
        }
    }
}
