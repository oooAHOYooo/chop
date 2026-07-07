import SwiftUI

struct GlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(28)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.28), .white.opacity(0.02)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.55), .white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.4
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.25), radius: 24, y: 14)
    }
}

struct ModeCardButton: View {
    let mode: WritingMode
    let action: () -> Void

    @State private var hovering = false
    @State private var pressed = false
    @State private var appeared = false

    var body: some View {
        Button(action: action) {
            GlassCard {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: mode.icon)
                        .font(.system(size: 44, weight: .thin))
                        .foregroundStyle(.primary)
                        .rotationEffect(.degrees(hovering ? -6 : 0))
                    Spacer(minLength: 8)
                    Text(mode.title)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                    Text(mode.tagline)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 220)
            }
            .scaleEffect(pressed ? 0.96 : (hovering ? 1.045 : 1.0))
            .rotation3DEffect(
                .degrees(hovering ? 2 : 0),
                axis: (x: 1, y: -1, z: 0)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .scaleEffect(appeared ? 1 : 0.85)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.45, dampingFraction: 0.65), value: hovering)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: pressed)
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double.random(in: 0...0.15)), value: appeared)
        .onAppear { appeared = true }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded { _ in pressed = false }
        )
    }
}
