import SwiftUI

enum MoveQuality {
    case brilliant, good, normal, inaccuracy, mistake, blunder
    var label: String {
        switch self {
        case .brilliant: return "Brilliant"
        case .good: return "Strong"
        case .normal: return "Book"
        case .inaccuracy: return "Inaccuracy"
        case .mistake: return "Mistake"
        case .blunder: return "Blunder"
        }
    }
    var color: Color {
        switch self {
        case .brilliant: return Theme.blue
        case .good: return Theme.good
        case .normal: return Color.gray
        case .inaccuracy: return Theme.gold
        case .mistake: return Color.orange
        case .blunder: return Theme.bad
        }
    }
    var symbol: String {
        switch self {
        case .brilliant: return "sparkles"
        case .good: return "hand.thumbsup.fill"
        case .normal: return "book.fill"
        case .inaccuracy: return "questionmark"
        case .mistake: return "exclamationmark"
        case .blunder: return "exclamationmark.2"
        }
    }
}

struct Annotation {
    var quality: MoveQuality
    var eval: Double // pawns, white perspective
    var note: String
    var bestFrom: String? = nil
    var bestTo: String? = nil
}

struct HistoricGame: Identifiable {
    let id: String
    let title: String
    let white: String
    let black: String
    let year: String
    let event: String
    let result: String
    let blurb: String
    let moves: [String]
    let notes: [Int: Annotation]
}

enum GameLibrary {
    static let all: [HistoricGame] = [opera, immortal, evergreen]

    static let opera = HistoricGame(
        id: "opera", title: "The Opera Game", white: "Paul Morphy", black: "Duke of Brunswick & Count Isouard",
        year: "1858", event: "Paris Opera House", result: "1-0",
        blurb: "A masterclass in rapid development and open lines, played during a performance of Norma.",
        moves: ["e4", "e5", "Nf3", "d6", "d4", "Bg4", "dxe5", "Bxf3", "Qxf3", "dxe5", "Bc4", "Nf6", "Qb3", "Qe7",
                "Nc3", "c6", "Bg5", "b5", "Nxb5", "cxb5", "Bxb5+", "Nbd7", "O-O-O", "Rd8", "Rxd7", "Rxd7", "Rd1", "Qe6",
                "Bxd7+", "Nxd7", "Qb8+", "Nxb8", "Rd8#"],
        notes: [
            0: Annotation(quality: .normal, eval: 0.3, note: "Morphy claims the center and opens lines for his bishop and queen."),
            5: Annotation(quality: .inaccuracy, eval: 0.3, note: "Pinning the knight is natural, but trading a developed bishop early gives White the initiative.", bestFrom: "g8", bestTo: "f6"),
            7: Annotation(quality: .inaccuracy, eval: 0.8, note: "Black gives up the bishop pair and White recaptures with tempo on the queen.", bestFrom: "d6", bestTo: "e5"),
            12: Annotation(quality: .good, eval: 1.0, note: "Qb3 hits both f7 and b7 at once, a double attack."),
            13: Annotation(quality: .mistake, eval: 1.6, note: "Defending b7 with the queen is passive. Black needed to counter in the center.", bestFrom: "d8", bestTo: "d7"),
            16: Annotation(quality: .good, eval: 1.8, note: "The bishop pins the knight to the queen, increasing the pressure."),
            17: Annotation(quality: .blunder, eval: 3.2, note: "Black grabs space but ignores development. The b5 pawn is overloaded.", bestFrom: "b8", bestTo: "d7"),
            18: Annotation(quality: .brilliant, eval: 4.0, note: "A knight sacrifice that tears open the queenside and keeps the initiative."),
            20: Annotation(quality: .good, eval: 4.5, note: "Check! The bishop forces Black's knight to block."),
            22: Annotation(quality: .good, eval: 5.0, note: "Castling queenside brings the rook to the open d-file with tension."),
            24: Annotation(quality: .good, eval: 6.0, note: "Rxd7 removes the defender and doubles the pressure."),
            28: Annotation(quality: .brilliant, eval: 9.0, note: "The legendary queen sacrifice. Every piece now joins the attack."),
            30: Annotation(quality: .brilliant, eval: 99, note: "Qb8+! forces the knight to capture, opening d8 for mate."),
            32: Annotation(quality: .brilliant, eval: 99, note: "Rd8 is checkmate. Every White piece took part in the attack.", bestFrom: "d1", bestTo: "d8")
        ])

    static let immortal = HistoricGame(
        id: "immortal", title: "The Immortal Game", white: "Adolf Anderssen", black: "Lionel Kieseritzky",
        year: "1851", event: "London", result: "1-0",
        blurb: "Anderssen sacrifices both rooks and his queen to deliver a stunning checkmate with minor pieces.",
        moves: ["e4", "e5", "f4", "exf4", "Bc4", "Qh4+", "Kf1", "b5", "Bxb5", "Nf6", "Nf3", "Qh6", "d3", "Nh5",
                "Nh4", "Qg5", "Nf5", "c6", "g4", "Nf6", "Rg1", "cxb5", "h4", "Qg6", "h5", "Qg5", "Qf3", "Ng8",
                "Bxf4", "Qf6", "Nc3", "Bc5", "Nd5", "Qxb2", "Bd6", "Bxg1", "e5", "Qxa1+", "Ke2", "Na6",
                "Nxg7+", "Kd8", "Qf6+", "Nxf6", "Be7#"],
        notes: [
            2: Annotation(quality: .normal, eval: 0.2, note: "The King's Gambit: White offers a pawn for rapid attack."),
            5: Annotation(quality: .normal, eval: 0.0, note: "Black's check forces White to give up castling rights."),
            7: Annotation(quality: .inaccuracy, eval: 0.2, note: "Black tries to deflect the bishop but loses time.", bestFrom: "g8", bestTo: "f6"),
            8: Annotation(quality: .mistake, eval: 0.4, note: "Taking the pawn pulls the bishop off the kingside, but it costs development.", bestFrom: "d2", bestTo: "d3"),
            18: Annotation(quality: .brilliant, eval: -1.0, note: "g4 sacrifices a pawn to drive the knight back and open lines."),
            20: Annotation(quality: .brilliant, eval: -3.0, note: "Rg1 ignores material for activity, a bold decision."),
            26: Annotation(quality: .good, eval: -2.0, note: "Qf3 builds the attack on f7 and the long diagonal."),
            32: Annotation(quality: .brilliant, eval: -4.0, note: "Nd5! A deep quiet move ignoring the threat to the rook."),
            34: Annotation(quality: .brilliant, eval: -6.0, note: "Bd6!! White gives up his queen's rook, and soon more."),
            36: Annotation(quality: .brilliant, eval: 5.0, note: "e5! threatens mate and ends Black's counterplay."),
            38: Annotation(quality: .blunder, eval: 99, note: "Taking the second rook walks into a forced mate.", bestFrom: "g8", bestTo: "e7"),
            40: Annotation(quality: .brilliant, eval: 99, note: "Nxg7+ begins the final combination."),
            42: Annotation(quality: .brilliant, eval: 99, note: "The queen sacrifice that forces mate."),
            44: Annotation(quality: .brilliant, eval: 99, note: "Be7# is checkmate with just three minor pieces.", bestFrom: "d6", bestTo: "e7")
        ])

    static let evergreen = HistoricGame(
        id: "evergreen", title: "The Evergreen Game", white: "Adolf Anderssen", black: "Jean Dufresne",
        year: "1852", event: "Berlin", result: "1-0",
        blurb: "A sparkling attack where Anderssen abandons material for a perfect mating net.",
        moves: ["e4", "e5", "Nf3", "Nc6", "Bc4", "Bc5", "b4", "Bxb4", "c3", "Ba5", "d4", "exd4", "O-O", "d3",
                "Qb3", "Qf6", "e5", "Qg6", "Re1", "Nge7", "Ba3", "b5", "Qxb5", "Rb8", "Qa4", "Bb6", "Nbd2", "Bb7",
                "Ne4", "Qf5", "Bxd3", "Qh5", "Nf6+", "gxf6", "exf6", "Rg8", "Rad1", "Qxf3", "Rxe7+", "Nxe7",
                "Qxd7+", "Kxd7", "Bf5+", "Ke8", "Bd7+", "Kf8", "Bxe7#"],
        notes: [
            6: Annotation(quality: .normal, eval: 0.3, note: "The Evans Gambit: a pawn for rapid development."),
            12: Annotation(quality: .good, eval: 0.5, note: "Castling sidesteps the pawn grab and aims at the e-file."),
            16: Annotation(quality: .good, eval: 1.0, note: "e5 gains space and kicks the queen."),
            20: Annotation(quality: .good, eval: 1.5, note: "Ba3 prevents Black from castling and ties down the king."),
            32: Annotation(quality: .brilliant, eval: 2.5, note: "Nf6+ drags the pawn open and exposes the king."),
            38: Annotation(quality: .brilliant, eval: 4.0, note: "Rxe7+! The first of two spectacular sacrifices."),
            40: Annotation(quality: .brilliant, eval: 99, note: "Queen sacrifice! Qxd7+ forces the king into a mating net."),
            46: Annotation(quality: .brilliant, eval: 99, note: "Bd7+ sets up the final blow."),
            48: Annotation(quality: .brilliant, eval: 99, note: "Bxe7# is checkmate. Three pieces, a full board of sacrifices.", bestFrom: "d7", bestTo: "e7")
        ])
}
