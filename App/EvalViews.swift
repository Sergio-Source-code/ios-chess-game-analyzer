import SwiftUI

func clampedEval(_ e: Double) -> Double { max(-8, min(8, e > 50 ? 8 : (e < -50 ? -8 : e))) }

func evalText(_ e: Double) -> String {
    if e > 50 { return "1-0" }
    if e < -50 { return "0-1" }
    return String(format: "%+.1f", e)
}

struct EvalBar: View {
    let eval: Double
    var body: some View {
        GeometryReader { geo in
            let frac = (clampedEval(eval) + 8) / 16
            ZStack(alignment: .bottom) {
                Rectangle().fill(Color(white: 0.12))
                Rectangle().fill(Color(white: 0.95))
                    .frame(height: geo.size.height * frac)
                    .animation(.spring(duration: 0.4), value: eval)
            }
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .frame(width: 14)
    }
}

struct EvalChart: View {
    let model: GameModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Advantage over time", systemImage: "chart.xyaxis.line")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Spacer()
                Text(evalText(model.evalNow))
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(Theme.gold)
            }
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let n = max(1, model.plies.count)
                let pts: [CGPoint] = model.plies.enumerated().map { (i, p) in
                    CGPoint(x: w * CGFloat(i + 1) / CGFloat(n),
                            y: h * (1 - CGFloat((clampedEval(p.eval) + 8) / 16)))
                }
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(Color.white.opacity(0.04))
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h / 2))
                        p.addLine(to: CGPoint(x: w, y: h / 2))
                    }.stroke(Color.white.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h / 2))
                        for pt in pts { p.addLine(to: pt) }
                        p.addLine(to: CGPoint(x: w, y: h / 2))
                        p.closeSubpath()
                    }.fill(LinearGradient(colors: [Theme.gold.opacity(0.35), Theme.gold.opacity(0.05)],
                                          startPoint: .top, endPoint: .bottom))
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: h / 2))
                        for pt in pts { p.addLine(to: pt) }
                    }.stroke(Theme.gold, style: StrokeStyle(lineWidth: 2, lineJoin: .round))
                    ForEach(Array(model.plies.enumerated()), id: \.offset) { (i, p) in
                        if p.quality != .normal {
                            Circle().fill(p.quality.color)
                                .frame(width: 7, height: 7)
                                .position(pts[i])
                        }
                    }
                    if model.index > 0 {
                        Rectangle().fill(Color.white.opacity(0.8))
                            .frame(width: 1.5, height: h)
                            .position(x: pts[min(model.index, n) - 1].x, y: h / 2)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                    let i = Int((v.location.x / w * CGFloat(n)).rounded())
                    model.go(i)
                })
            }
            .frame(height: 90)
        }
        .card()
    }
}

struct MaterialRow: View {
    let board: Board
    var body: some View {
        let bal = board.materialBalance
        HStack(spacing: 6) {
            Image(systemName: "scalemass.fill").foregroundStyle(Theme.gold)
            Text(bal == 0 ? "Material is even" : (bal > 0 ? "White is up \(bal)" : "Black is up \(-bal)"))
                .font(.system(.footnote, design: .rounded, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }
}
