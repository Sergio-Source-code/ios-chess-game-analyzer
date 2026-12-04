import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Study the masters move by move, with arrows, advantage graphs and key moments.")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                    ForEach(GameLibrary.all) { game in
                        NavigationLink {
                            AnalysisView(game: game)
                        } label: {
                            GameCard(game: game)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Gambit Lab")
        }
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }
}

struct GameCard: View {
    let game: HistoricGame
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundStyle(Theme.goldGradient)
                    .font(.title3)
                Text(game.title)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Spacer()
                Text(game.year)
                    .font(.system(.footnote, design: .rounded, weight: .bold))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Theme.gold.opacity(0.2), in: Capsule())
                    .foregroundStyle(Theme.gold)
            }
            Text("\(game.white) vs \(game.black)")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
            Text(game.blurb)
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
            HStack {
                Label(game.event, systemImage: "mappin.and.ellipse")
                Spacer()
                Label("\(game.moves.count / 2 + game.moves.count % 2) moves", systemImage: "arrow.left.arrow.right")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}
