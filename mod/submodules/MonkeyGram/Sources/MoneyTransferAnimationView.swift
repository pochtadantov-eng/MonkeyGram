import SwiftUI

@available(iOS 16.0, *)
struct MoneyTransferAnimationView: View {
    let amount: Double
    let currency: Currency
    var onEnd: () -> Void

    @State private var progress: CGFloat = 0
    @State private var popped: Bool = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.18))
                        .frame(width: 180, height: 180)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 180, height: 180)
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 4) {
                        if popped {
                            Image(systemName: "checkmark").font(.system(size: 60, weight: .bold)).foregroundStyle(color)
                        } else {
                            Image(systemName: "paperplane.fill").font(.system(size: 54)).foregroundStyle(color)
                        }
                    }
                }
                Text(popped ? "Отправлено" : "Отправляем…")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                Text("\(Fmt.dec(amount)) \(currency.symbol)")
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1)) { progress = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation { popped = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                onEnd()
            }
        }
    }

    private var color: Color {
        switch currency {
        case .stars: return TG.stars
        case .ton: return TG.ton
        case .gram: return TG.gram
        }
    }
}
