import SwiftUI

struct PlayerAvatarView: View {
    let name: String
    let colorIndex: Int
    var size: CGFloat = 36
    
    private var color: PlayerColorSet {
        PLAYER_COLORS[colorIndex % PLAYER_COLORS.count]
    }
    
    var body: some View {
        Text(name.prefix(1).uppercased())
            .font(.system(size: size * 0.45, weight: .bold))
            .foregroundColor(color.text)
            .frame(width: size, height: size)
            .background(color.bg)
            .cornerRadius(size * 0.35)
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.35)
                    .stroke(color.border, lineWidth: 1)
            )
            .accessibilityHidden(true)
    }
}
