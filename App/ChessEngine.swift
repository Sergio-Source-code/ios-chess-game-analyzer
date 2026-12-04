import Foundation

struct Square: Hashable {
    var file: Int // 0...7 = a...h
    var rank: Int // 0...7 = 1...8
    var name: String {
        let f = String(UnicodeScalar(UInt8(97 + file)))
        return "\(f)\(rank + 1)"
    }
    init(file: Int, rank: Int) { self.file = file; self.rank = rank }
    init?(_ s: String) {
        let u = Array(s.utf8)
        guard u.count == 2, u[0] >= 97, u[0] <= 104, u[1] >= 49, u[1] <= 56 else { return nil }
        file = Int(u[0]) - 97
        rank = Int(u[1]) - 49
    }
}

struct Piece: Equatable {
    var kind: Character // p n b r q k
    var white: Bool
    var symbol: String {
        switch (kind, white) {
        case ("k", true): return "♔"
        case ("q", true): return "♕"
        case ("r", true): return "♖"
        case ("b", true): return "♗"
        case ("n", true): return "♘"
        case ("p", true): return "♙"
        case ("k", false): return "♚"
        case ("q", false): return "♛"
        case ("r", false): return "♜"
        case ("b", false): return "♝"
        case ("n", false): return "♞"
        default: return "♟"
        }
    }
    var value: Int {
        switch kind {
        case "q": return 9
        case "r": return 5
        case "b", "n": return 3
        case "p": return 1
        default: return 0
        }
    }
}

struct Board {
    var cells: [Piece?] = Array(repeating: nil, count: 64)
    var whiteToMove = true

    subscript(s: Square) -> Piece? {
        get { cells[s.rank * 8 + s.file] }
        set { cells[s.rank * 8 + s.file] = newValue }
    }

    static func start() -> Board {
        var b = Board()
        let back: [Character] = ["r", "n", "b", "q", "k", "b", "n", "r"]
        for f in 0..<8 {
            b[Square(file: f, rank: 0)] = Piece(kind: back[f], white: true)
            b[Square(file: f, rank: 1)] = Piece(kind: "p", white: true)
            b[Square(file: f, rank: 6)] = Piece(kind: "p", white: false)
            b[Square(file: f, rank: 7)] = Piece(kind: back[f], white: false)
        }
        return b
    }

    var materialBalance: Int {
        var t = 0
        for p in cells { if let p = p { t += p.white ? p.value : -p.value } }
        return t
    }

    // Applies a SAN move. Returns from/to squares and whether it captured.
    mutating func apply(san raw: String) -> (from: Square, to: Square, capture: Bool)? {
        var san = raw.replacingOccurrences(of: "+", with: "")
            .replacingOccurrences(of: "#", with: "")
            .replacingOccurrences(of: "!", with: "")
            .replacingOccurrences(of: "?", with: "")
        let white = whiteToMove
        let homeRank = white ? 0 : 7
        defer { whiteToMove.toggle() }

        if san == "O-O" || san == "O-O-O" {
            let short = san == "O-O"
            let from = Square(file: 4, rank: homeRank)
            let to = Square(file: short ? 6 : 2, rank: homeRank)
            let rookFrom = Square(file: short ? 7 : 0, rank: homeRank)
            let rookTo = Square(file: short ? 5 : 3, rank: homeRank)
            self[to] = self[from]; self[from] = nil
            self[rookTo] = self[rookFrom]; self[rookFrom] = nil
            return (from, to, false)
        }

        var promotion: Character? = nil
        if let eq = san.firstIndex(of: "=") {
            promotion = Character(san[san.index(after: eq)...].lowercased())
            san = String(san[..<eq])
        }
        let capture = san.contains("x")
        san = san.replacingOccurrences(of: "x", with: "")
        var chars = Array(san)
        var kind: Character = "p"
        if let f = chars.first, f.isUppercase { kind = Character(f.lowercased()); chars.removeFirst() }
        guard chars.count >= 2, let to = Square(String(chars.suffix(2))) else { return nil }
        let hint = Array(chars.dropLast(2))
        var hintFile: Int? = nil
        var hintRank: Int? = nil
        for h in hint {
            if let a = h.asciiValue {
                if a >= 97 && a <= 104 { hintFile = Int(a) - 97 }
                if a >= 49 && a <= 56 { hintRank = Int(a) - 49 }
            }
        }

        var candidates: [Square] = []
        for r in 0..<8 {
            for f in 0..<8 {
                let s = Square(file: f, rank: r)
                guard let p = self[s], p.white == white, p.kind == kind else { continue }
                if let hf = hintFile, hf != f { continue }
                if let hr = hintRank, hr != r { continue }
                if canReach(from: s, to: to, piece: p, capture: capture) { candidates.append(s) }
            }
        }
        // Disambiguate by king safety if needed
        var from: Square? = candidates.first
        if candidates.count > 1 {
            for c in candidates {
                var copy = self
                copy[to] = copy[c]; copy[c] = nil
                if !copy.kingInCheck(white: white) { from = c; break }
            }
        }
        guard let src = from, let piece = self[src] else { return nil }
        // En passant
        if kind == "p" && capture && self[to] == nil {
            self[Square(file: to.file, rank: src.rank)] = nil
        }
        self[to] = piece
        self[src] = nil
        if let pr = promotion { self[to] = Piece(kind: pr, white: white) }
        return (src, to, capture)
    }

    private func pathClear(from: Square, to: Square) -> Bool {
        let df = (to.file - from.file).signum()
        let dr = (to.rank - from.rank).signum()
        var f = from.file + df
        var r = from.rank + dr
        while f != to.file || r != to.rank {
            if self[Square(file: f, rank: r)] != nil { return false }
            f += df; r += dr
        }
        return true
    }

    private func canReach(from: Square, to: Square, piece: Piece, capture: Bool) -> Bool {
        let df = to.file - from.file
        let dr = to.rank - from.rank
        switch piece.kind {
        case "n": return abs(df * dr) == 2
        case "k": return max(abs(df), abs(dr)) == 1
        case "b": return abs(df) == abs(dr) && df != 0 && pathClear(from: from, to: to)
        case "r": return (df == 0) != (dr == 0) && pathClear(from: from, to: to)
        case "q":
            return ((abs(df) == abs(dr) && df != 0) || ((df == 0) != (dr == 0))) && pathClear(from: from, to: to)
        default:
            let dir = piece.white ? 1 : -1
            if capture { return abs(df) == 1 && dr == dir }
            if df != 0 { return false }
            if dr == dir { return true }
            let start = piece.white ? 1 : 6
            return from.rank == start && dr == 2 * dir && self[Square(file: from.file, rank: from.rank + dir)] == nil
        }
    }

    func kingInCheck(white: Bool) -> Bool {
        var king: Square? = nil
        for r in 0..<8 { for f in 0..<8 {
            let s = Square(file: f, rank: r)
            if let p = self[s], p.kind == "k", p.white == white { king = s }
        } }
        guard let k = king else { return false }
        for r in 0..<8 { for f in 0..<8 {
            let s = Square(file: f, rank: r)
            if let p = self[s], p.white != white, canReach(from: s, to: k, piece: p, capture: true) { return true }
        } }
        return false
    }
}
