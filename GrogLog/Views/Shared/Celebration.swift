import SwiftUI

/// Marking a day alcohol-free is the outcome the app exists for, so it is answered with more than a tick: confetti
/// and a badge over the whole window. Only a mark made by hand celebrates; one arriving by sync or a shortcut does not.
@Observable final class Celebration {
    private(set) var bursts = 0

    func alcoholFree() { bursts += 1 }
}

extension Logbook {
    /// Marks the day dry and celebrates it.
    func markAlcoholFree(on day: DayKey, _ celebration: Celebration) {
        setAlcoholFree(true, on: day)
        celebration.alcoholFree()
    }
}

/// Mounted once over the tabs. Draws nothing and takes no touches between bursts.
struct CelebrationOverlay: View {
    @Environment(Celebration.self) private var celebration
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var started: Date?

    var body: some View {
        ZStack {
            if let started, !reduceMotion {
                Confetti(started: started, seed: UInt64(celebration.bursts))
            }
            Badge(trigger: celebration.bursts, still: reduceMotion)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .sensoryFeedback(.success, trigger: celebration.bursts)
        .onChange(of: celebration.bursts) {
            let now = Date.now
            started = now
            Task {
                try? await Task.sleep(for: .seconds(Confetti.life))
                if started == now { started = nil }
            }
        }
    }
}

private struct Badge: View {
    let trigger: Int
    let still: Bool

    struct Pose {
        var scale = 0.4
        var opacity = 0.0
        var lift = 0.0
    }

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 92, height: 92)
                .background(Color.dry.gradient, in: .circle)
                .shadow(color: Color.dry.opacity(0.6), radius: 18)
            Text("Alcohol-free day")
                .font(.title3.bold())
        }
        .padding(28)
        .glassEffect(.regular, in: .rect(cornerRadius: 32))
        .keyframeAnimator(initialValue: Pose(), trigger: trigger) { view, pose in
            view.scaleEffect(still ? 1 : pose.scale).opacity(pose.opacity).offset(y: still ? 0 : pose.lift)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                SpringKeyframe(1.12, duration: 0.3, spring: .bouncy)
                SpringKeyframe(1, duration: 0.25)
                LinearKeyframe(1, duration: 0.9)
                CubicKeyframe(0.9, duration: 0.35)
            }
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.15)
                LinearKeyframe(1, duration: 1.3)
                CubicKeyframe(0, duration: 0.35)
            }
            KeyframeTrack(\.lift) {
                LinearKeyframe(0, duration: 1.45)
                CubicKeyframe(-30, duration: 0.35)
            }
        }
    }
}

/// Two cannons at the bottom corners firing up and inwards; each piece slows under drag, falls at its terminal speed
/// and flutters as it goes. Laid out from a seed, so a burst is drawn from the time alone.
private struct Confetti: View {
    static let life = 3.2
    let started: Date
    let seed: UInt64

    private struct Piece {
        let left: Bool
        let velocity: CGVector
        let colour: Color
        let leaf: Bool
        let size: CGFloat
        let spin: Double
        let wobble: Double
        let phase: Double
    }

    private static let colours: [Color] = [.dry, .grog, .white, .mint, .yellow, Color(red: 0.55, green: 0.9, blue: 0.7)]

    private var pieces: [Piece] {
        var random = SplitMix(seed: seed)
        return (0..<110).map { index in
            let left = index.isMultiple(of: 2)
            // Up and in, at between 55 and 80 degrees from the ground.
            let angle = Double.random(in: 55...80, using: &random) * .pi / 180
            let speed = Double.random(in: 900...1600, using: &random)
            return Piece(
                left: left,
                velocity: CGVector(dx: (left ? 1 : -1) * cos(angle) * speed, dy: -sin(angle) * speed),
                colour: Self.colours[Int.random(in: 0..<Self.colours.count, using: &random)],
                leaf: Double.random(in: 0...1, using: &random) < 0.22,
                size: .random(in: 7...12, using: &random),
                spin: .random(in: 4...12, using: &random),
                wobble: .random(in: 3...7, using: &random),
                phase: .random(in: 0...(2 * .pi), using: &random)
            )
        }
    }

    var body: some View {
        let pieces = pieces
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSince(started)
            Canvas { context, size in
                guard let leaf = context.resolveSymbol(id: 0) else { return }
                let drag = 2.2
                let gravity = 2400.0
                let fade = max(0, min(1, (Self.life - t) / 0.6))
                for piece in pieces {
                    // Velocity decays by drag towards a terminal fall of gravity / drag.
                    let decay = (1 - exp(-drag * t)) / drag
                    let terminal = gravity / drag
                    let x = (piece.left ? 0 : size.width) + piece.velocity.dx * decay + sin(t * piece.wobble + piece.phase) * 14 * min(t, 1)
                    let y = size.height + (piece.velocity.dy - terminal) * decay + terminal * t
                    guard y < size.height + 40 else { continue }
                    var layer = context
                    layer.opacity = fade
                    layer.translateBy(x: x, y: y)
                    layer.rotate(by: .radians(t * piece.spin + piece.phase))
                    if piece.leaf {
                        layer.draw(leaf, at: .zero)
                    } else {
                        // A strip turning over: its width follows the cosine of the spin.
                        let turn = abs(cos(t * piece.spin * 1.3 + piece.phase))
                        let rect = CGRect(x: -piece.size * turn / 2, y: -piece.size / 3, width: max(1, piece.size * turn), height: piece.size * 0.66)
                        layer.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(piece.colour))
                    }
                }
            } symbols: {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.dry)
                    .tag(0)
            }
        }
        .ignoresSafeArea()
    }
}

/// A small seeded generator, so a burst's layout is fixed across the frames that draw it.
private struct SplitMix: RandomNumberGenerator {
    var seed: UInt64

    mutating func next() -> UInt64 {
        seed &+= 0x9E37_79B9_7F4A_7C15
        var z = seed
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// A light sweeping across an alcohol-free day now and then, with a sparkle as it passes the corner. Each cell's
/// sweep is delayed by its place in the month, so the light crosses the calendar as one diagonal wave. Still under
/// Reduce Motion.
struct Glisten<S: Shape>: ViewModifier {
    let shape: S
    /// The cell's column plus its row, which orders the wave.
    let place: Int
    let on: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static var cycle: Double { 4.5 }
    private static var step: Double { 0.09 }

    struct Light {
        var sweep = -1.0
        var sparkle = 0.0
    }

    func body(content: Content) -> some View {
        let wait = Double(place) * Self.step
        content
            .overlay {
                if on, !reduceMotion {
                    GeometryReader { geometry in
                        let width = geometry.size.width
                        Color.clear
                            .keyframeAnimator(initialValue: Light(), repeating: true) { view, light in
                                view
                                    .overlay {
                                        LinearGradient(colors: [.clear, .white.opacity(0.5), .clear], startPoint: .leading, endPoint: .trailing)
                                            .frame(width: width * 0.55)
                                            .rotationEffect(.degrees(18))
                                            .scaleEffect(y: 1.6)
                                            .offset(x: light.sweep * width)
                                            .blendMode(.plusLighter)
                                    }
                                    .overlay(alignment: .topTrailing) {
                                        Image(systemName: "sparkle")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(.white)
                                            .scaleEffect(light.sparkle)
                                            .rotationEffect(.degrees(light.sparkle * 90))
                                            .opacity(light.sparkle)
                                            .padding(5)
                                    }
                            } keyframes: { _ in
                                KeyframeTrack(\.sweep) {
                                    LinearKeyframe(-1, duration: wait)
                                    CubicKeyframe(1.2, duration: 1.1)
                                    LinearKeyframe(1.2, duration: Self.cycle - 1.1 - wait)
                                }
                                KeyframeTrack(\.sparkle) {
                                    LinearKeyframe(0, duration: wait + 0.55)
                                    SpringKeyframe(1, duration: 0.3, spring: .bouncy)
                                    CubicKeyframe(0, duration: 0.45)
                                    LinearKeyframe(0, duration: Self.cycle - 1.3 - wait)
                                }
                            }
                    }
                    .clipShape(shape)
                    .allowsHitTesting(false)
                }
            }
    }
}
