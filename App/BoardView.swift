import SwiftUI

struct ArrowShape: Shape {
    var from: CGPoint
    var to: CGPoint
    var width: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let dx = to.x - from.x
        let dy = to.y - from.y
        let len = max(1, sqrt(dx * dx + dy * dy))
        let ux = dx / len
        let uy = dy / len
        let head = width * 2.2
        let shaftEnd = CGPoint(x: to.x - ux * head, y: to.y - uy * head)
        let nx = -uy
        let ny = ux
        let hw = width / 2
        p.move(to: CGPoint(x: from.x + nx * hw, y: from.y + ny * hw))
        p.addLine(to: CGPoint(x: shaftEnd.x + nx * hw, y: shaftEnd.y + ny * hw))
        p.addLine(to: CGPoint(x: shaftEnd.x + nx * width * 1.1, y: shaftEnd.y + ny * width * 1.1))
        p.addLine(to: to)
        p.addLine(to: CGPoint(x: shaftEnd.x - nx * width * 1.1, y: shaftEnd.y - ny * width * 1.1))
        p.addLine(to: CGPoint(x: shaftEnd.x - nx * hw, y: shaftEnd.y - ny * hw))
        p.addLine(to: CGPoint(x: from.x - nx * hw, y: from.y - ny * hw))
        p.closeSubpath()
        return p
    }
}

struct BoardView: View {
    let model: GameModel

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let cell = size / 8
            ZStack(alignment: .topLeading) {
                squares(cell: cell)
                highlights(cell: cell)
                pieces(cell: cell)
                arrows(cell: cell)
                coordinates(cell: cell)
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: .black.opacity(0.5), radius: 14, y: 8)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func center(_ s: Square, _ cell: CGFloat) -> CGPoint {
        let f = model.flipped ? 7 - s.file : s.file
        let r = model.flipped ? s.rank : 7 - s.rank
        return CGPoint(x: (CGFloat(f) + 0.5) * cell, y: (CGFloat(r) + 0.5) * cell)
    }

    private func squares(cell: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(0..<8, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { f in
                        Rectangle()
                            .fill((r + f) % 2 == 0 ? Theme.lightSquare : Theme.darkSquare)
                            .frame(width: cell, height: cell)
                    }
                }
            }
        }
    }

    private func highlights(cell: CGFloat) -> some View {
        ZStack {
            if let ply = model.current {
                ForEach([ply.from, ply.to], id: \.self) { s in
                    Rectangle()
                        .fill(ply.quality.color.opacity(0.45))
                        .frame(width: cell, height: cell)
                        .position(center(s, cell))
                }
            }
        }
    }

    private func pieces(cell: CGFloat) -> some View {
        let b = model.board
        return ZStack {
            ForEach(0..<64, id: \.self) { i in
                let s = Square(file: i % 8, rank: i / 8)
                if let p = b[s] {
                    Text(p.symbol)
                        .font(.system(size: cell * 0.82))
                        .foregroundStyle(p.white ? Color.white : Color.black)
                        .shadow(color: p.white ? .black.opacity(0.7) : .white.opacity(0.3), radius: 1)
                        .frame(width: cell, height: cell)
                        .position(center(s, cell))
                }
            }
        }
        .animation(.spring(duration: 0.3), value: model.index)
    }

    private func arrows(cell: CGFloat) -> some View {
        ZStack {
            if model.showArrows, let ply = model.current {
                ArrowShape(from: center(ply.from, cell), to: center(ply.to, cell), width: cell * 0.2)
                    .fill(ply.quality == .normal ? Theme.blue.opacity(0.75) : ply.quality.color.opacity(0.8))
                if model.showBest, let best = ply.best {
                    ArrowShape(from: center(best.0, cell), to: center(best.1, cell), width: cell * 0.16)
                        .fill(Theme.good.opacity(0.85))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func coordinates(cell: CGFloat) -> some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                let file = model.flipped ? 7 - i : i
                let rank = model.flipped ? i : 7 - i
                Text(String(UnicodeScalar(UInt8(97 + file))))
                    .font(.system(size: cell * 0.18, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.darkSquare.opacity(0.9))
                    .position(x: (CGFloat(i) + 0.88) * cell, y: 7.9 * cell + cell * 0.1)
                Text("\(rank + 1)")
                    .font(.system(size: cell * 0.18, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.lightSquare.opacity(0.9))
                    .position(x: cell * 0.1, y: (CGFloat(i) + 0.14) * cell)
            }
        }
        .allowsHitTesting(false)
    }
}
