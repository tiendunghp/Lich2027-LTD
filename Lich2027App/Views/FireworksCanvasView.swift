import SwiftUI

/// Crisp 3-ring multicolor fireworks (2 opening bursts, steady 1 burst every 3s, ~3s graceful fade).
struct FireworksCanvasView: View {
    private struct Particle {
        var x: Double
        var y: Double
        var vx: Double
        var vy: Double
        var alpha: Double
        var decay: Double
        var color: Color
        var width: Double
        var trail: [CGPoint]
    }

    @State private var particles: [Particle] = []
    @State private var lastBurstTime: TimeInterval = 0

    private let palettes: [[Color]] = [
        [Color(red: 1, green: 0.84, blue: 0), Color(red: 1, green: 0.18, blue: 0.48), Color(red: 0, green: 0.9, blue: 1), Color(red: 0.22, green: 1, blue: 0.61)],
        [Color(red: 1, green: 0.2, blue: 0.35), Color(red: 1, green: 0.85, blue: 0.24), Color(red: 0.22, green: 0.91, blue: 1), Color(red: 0.77, green: 0.36, blue: 1)],
        [Color(red: 0.82, green: 0.42, blue: 1), Color(red: 1, green: 0.31, blue: 0.64), Color(red: 1, green: 0.88, blue: 0.4), Color(red: 0.3, green: 0.91, blue: 1)]
    ]

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                for p in particles {
                    guard p.trail.count > 1 else { continue }
                    for i in 1..<p.trail.count {
                        let frac = Double(i) / Double(p.trail.count)
                        var path = Path()
                        path.move(to: p.trail[i - 1])
                        path.addLine(to: p.trail[i])
                        ctx.stroke(path, with: .color(p.color.opacity(p.alpha * frac)), lineWidth: max(0.8, p.width * frac))
                    }
                    let tipRect = CGRect(x: p.x - p.width * 0.6, y: p.y - p.width * 0.6, width: p.width * 1.2, height: p.width * 1.2)
                    ctx.fill(Path(ellipseIn: tipRect), with: .color(.white.opacity(p.alpha)))
                }
            }
            .onChange(of: timeline.date) { _, now in
                stepPhysics(now: now.timeIntervalSince1970)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            spawnBurst(at: CGPoint(x: 110, y: 150))
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                spawnBurst(at: CGPoint(x: 280, y: 170))
            }
            lastBurstTime = Date().timeIntervalSince1970
        }
    }

    private func spawnBurst(at center: CGPoint) {
        let pal = palettes.randomElement() ?? palettes[0]
        let outerSpeed = Double.random(in: 3.6...4.5)
        // Outer ring
        for i in 0..<40 {
            let angle = (Double.pi * 2.0 * Double(i)) / 40.0
            let speed = outerSpeed * Double.random(in: 0.88...1.08)
            particles.append(Particle(
                x: center.x, y: center.y,
                vx: cos(angle) * speed, vy: sin(angle) * speed,
                alpha: 1.0, decay: 0.0056,
                color: pal[i % pal.count], width: 2.2,
                trail: [center]
            ))
        }
        // Mid ring
        for j in 0..<20 {
            let angle = (Double.pi * 2.0 * Double(j)) / 20.0 + 0.1
            let speed = outerSpeed * 0.6
            particles.append(Particle(
                x: center.x, y: center.y,
                vx: cos(angle) * speed, vy: sin(angle) * speed,
                alpha: 1.0, decay: 0.006,
                color: pal[(j + 1) % pal.count], width: 1.8,
                trail: [center]
            ))
        }
    }

    private func stepPhysics(now: TimeInterval) {
        if now - lastBurstTime >= 3.0 {
            let x = Double.random(in: 70...320)
            let y = Double.random(in: 110...320)
            spawnBurst(at: CGPoint(x: x, y: y))
            lastBurstTime = now
        }
        var next: [Particle] = []
        next.reserveCapacity(particles.count)
        for var p in particles {
            p.trail.append(CGPoint(x: p.x, y: p.y))
            if p.trail.count > 7 { p.trail.removeFirst() }
            p.x += p.vx
            p.y += p.vy
            p.vx *= 0.948
            p.vy = p.vy * 0.948 + 0.015
            p.alpha -= p.decay
            if p.alpha > 0.025 { next.append(p) }
        }
        particles = next
    }
}
