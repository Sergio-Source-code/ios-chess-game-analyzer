import SwiftUI
import Observation

struct Ply {
    var san: String
    var from: Square
    var to: Square
    var capture: Bool
    var boardAfter: Board
    var eval: Double
    var quality: MoveQuality
    var note: String
    var best: (Square, Square)?
}

@Observable
final class GameModel {
    let game: HistoricGame
    var plies: [Ply] = []
    var index: Int = 0 // 0 = start, n = after n plies
    var showArrows = true
    var showBest = true
    var flipped = false
    var isPlaying = false
    private var timer: Timer?

    init(game: HistoricGame) {
        self.game = game
        var board = Board.start()
        var lastEval = 0.2
        for (i, san) in game.moves.enumerated() {
            guard let r = board.apply(san: san) else { break }
            var ann = game.notes[i]
            if ann == nil {
                let bal = Double(board.materialBalance)
                ann = Annotation(quality: .normal, eval: (lastEval * 0.6 + bal * 0.4), note: "")
            }
            let a = ann!
            lastEval = a.eval > 50 ? 12 : (a.eval < -50 ? -12 : a.eval)
            var best: (Square, Square)? = nil
            if let bf = a.bestFrom, let bt = a.bestTo, let f = Square(bf), let t = Square(bt) { best = (f, t) }
            plies.append(Ply(san: san, from: r.from, to: r.to, capture: r.capture, boardAfter: board,
                             eval: a.eval, quality: a.quality, note: a.note, best: best))
        }
    }

    var board: Board { index == 0 ? Board.start() : plies[index - 1].boardAfter }
    var current: Ply? { index == 0 ? nil : plies[index - 1] }
    var evalNow: Double { current?.eval ?? 0.2 }

    func go(_ i: Int) {
        withAnimation(.spring(duration: 0.3)) { index = max(0, min(plies.count, i)) }
    }
    func next() { go(index + 1) }
    func prev() { go(index - 1) }

    func togglePlay() {
        isPlaying.toggle()
        timer?.invalidate()
        if isPlaying {
            if index >= plies.count { index = 0 }
            timer = Timer.scheduledTimer(withTimeInterval: 1.4, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                if self.index >= self.plies.count { self.stop() } else { self.next() }
            }
        }
    }
    func stop() { isPlaying = false; timer?.invalidate(); timer = nil }

    func nextKeyMoment() {
        if let i = plies.indices.first(where: { $0 >= index && isKey(plies[$0]) }) { go(i + 1) }
    }
    func prevKeyMoment() {
        if let i = plies.indices.last(where: { $0 < index - 1 && isKey(plies[$0]) }) { go(i + 1) }
    }
    private func isKey(_ p: Ply) -> Bool { p.quality != .normal }
}
