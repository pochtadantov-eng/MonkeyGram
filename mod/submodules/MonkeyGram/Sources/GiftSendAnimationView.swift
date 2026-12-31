import SwiftUI

@available(iOS 16.0, *)
struct GiftSendAnimationView: View {
    let receipt: GiftReceipt
    private var gift: Gift { receipt.gift }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var onEnd: () -> Void

    @State private var phase: CGFloat = 0
    @State private var sparkles: [Spark] = (0..<14).map { _ in Spark.random() }

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
                .onTapGesture { onEnd() }

            ZStack {
                ForEach(sparkles) { s in
                    Text("✨")
                        .font(.system(size: 20 + s.scale * 10))
                        .opacity(1 - phase)
                        .offset(x: s.dx * phase, y: s.dy * phase)
                }

                RoundedRectangle(cornerRadius: 28)
                    .fill(backdrop)
                    .frame(width: 200, height: 200)
                    .shadow(color: .black.opacity(0.3), radius: 20)
                    .overlay(
                        Text(gift.emoji)
                            .font(.system(size: 110))
                            .scaleEffect(1 + 0.2 * sin(phase * .pi))
                    )
                    .rotationEffect(.degrees(Double(phase) * 8 - 4))
                    .scaleEffect(0.5 + 0.9 * phase)
                    .opacity(phase > 0.1 ? 1 : 0)
            }

            VStack {
                VStack(spacing: 4) {
                    Text(receipt.title).font(.headline).foregroundStyle(.white)
                    Text("MonkeyGram · Визуальный подарок").font(.caption).foregroundStyle(.white.opacity(0.85))
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(Capsule().fill(.black.opacity(0.4)))
                .multilineTextAlignment(.center)
                .padding(.top, 16)
                .padding(.horizontal)
                .opacity(phase > 0.4 ? 1 : 0)
                Spacer()
            }
        }
        .task {
            withAnimation(reduceMotion ? nil : .spring(response: 0.6, dampingFraction: 0.65)) {
                phase = 1
            }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            onEnd()
        }
    }

    private var backdrop: LinearGradient {
        if let hex = gift.backdrop {
            let c = Color(hex: hex)
            return LinearGradient(colors: [c.opacity(0.85), c], startPoint: .top, endPoint: .bottom)
        }
        return TG.giftGradient
    }
}

struct Spark: Identifiable {
    let id = UUID()
    let dx: CGFloat
    let dy: CGFloat
    let scale: CGFloat
    static func random() -> Spark {
        Spark(
            dx: CGFloat.random(in: -180...180),
            dy: CGFloat.random(in: -260 ... -40),
            scale: CGFloat.random(in: 0.4...1.2)
        )
    }
}
