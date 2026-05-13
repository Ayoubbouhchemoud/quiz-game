import SwiftUI

struct TimerView: View {
    let fraction: Double
    let remaining: Int
    
    private var isUrgent: Bool { fraction <= 0.25 }
    private var isWarning: Bool { fraction > 0.25 && fraction <= 0.5 }
    
    private var ringColor: Color {
        isUrgent ? AppTheme.red : isWarning ? AppTheme.amber : AppTheme.green
    }
    private var textColor: Color {
        isUrgent ? AppTheme.redLight : isWarning ? AppTheme.amberLight : AppTheme.greenLight
    }
    private var glowColor: Color {
        isUrgent ? AppTheme.red.opacity(0.3) : isWarning ? AppTheme.amber.opacity(0.25) : AppTheme.green.opacity(0.25)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.06), lineWidth: 6)
                .frame(width: 88, height: 88)
            
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 88, height: 88)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: fraction)
            
            Text("\(remaining)")
                .font(.system(size: 22, weight: .black))
                .foregroundColor(textColor)
                .animation(.ease(duration: 0.4), value: textColor)
        }
        .shadow(color: glowColor, radius: 8)
        .scaleEffect(isUrgent ? 1.04 : 1.0)
        .animation(isUrgent ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : .default, value: isUrgent)
        .accessibilityLabel("\(remaining) seconds remaining")
    }
}
