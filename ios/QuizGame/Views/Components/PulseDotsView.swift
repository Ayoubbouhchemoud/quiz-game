import SwiftUI

struct PulseDotsView: View {
    var count: Int = 3
    var color: Color = .white.opacity(0.25)
    var size: CGFloat = 6
    
    @State private var animating = false
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { i in
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .opacity(animating ? 1.0 : 0.25)
                    .animation(
                        Animation.easeInOut(duration: 1.0)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.3),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}
