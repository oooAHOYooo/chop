import SwiftUI

/// Slow-drifting, heavily blurred color blobs — the "melted glass" backdrop.
struct LiquidBackground: View {
    @State private var animate = false

    private let blobs: [(color: Color, size: CGFloat, start: UnitPoint, end: UnitPoint, delay: Double)] = [
        (.purple, 520, .topLeading, .bottomTrailing, 0),
        (.blue, 460, .bottomTrailing, .topLeading, 2),
        (.pink, 400, .bottomLeading, .topTrailing, 4),
        (.teal, 440, .topTrailing, .bottomLeading, 1)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color(nsColor: .windowBackgroundColor)

                ForEach(Array(blobs.enumerated()), id: \.offset) { _, blob in
                    Circle()
                        .fill(blob.color.opacity(0.35))
                        .frame(width: blob.size, height: blob.size)
                        .position(
                            x: animate ? proxy.size.width * blob.end.x : proxy.size.width * blob.start.x,
                            y: animate ? proxy.size.height * blob.end.y : proxy.size.height * blob.start.y
                        )
                        .animation(
                            .easeInOut(duration: 14)
                            .repeatForever(autoreverses: true)
                            .delay(blob.delay),
                            value: animate
                        )
                }
            }
            .blur(radius: 90)
            .overlay(.ultraThinMaterial)
            .ignoresSafeArea()
        }
        .onAppear { animate = true }
    }
}
