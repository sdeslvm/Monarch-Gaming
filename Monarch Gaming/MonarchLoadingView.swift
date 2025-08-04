import SwiftUI
import Foundation

// MARK: - Protocols for extensibility

protocol MonarchProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol MonarchBackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Enhanced loading structure

struct MonarchLoadingOverlay<Background: View>: View, MonarchProgressDisplayable {
    let progress: Double
    let backgroundView: Background
    
    var progressPercentage: Int { Int(progress * 100) }
    
    init(progress: Double, @ViewBuilder background: () -> Background) {
        self.progress = progress
        self.backgroundView = background()
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                backgroundView
                content(in: geo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    
    private func content(in geometry: GeometryProxy) -> some View {
        let isLandscape = geometry.size.width > geometry.size.height
        
        return Group {
            if isLandscape {
                horizontalLayout(in: geometry)
            } else {
                verticalLayout(in: geometry)
            }
        }
    }
    
    private func verticalLayout(in geometry: GeometryProxy) -> some View {
        VStack(spacing: 60) {
            Spacer()
            
            // Logo section
            VStack(spacing: 30) {
                MonarchSimpleLogo()
                    .frame(width: 80, height: 80)
                
                Text("Monarch")
                    .font(.system(size: 28, weight: .light, design: .default))
                    .foregroundColor(.white)
                    .tracking(2)
            }
            
            // Progress section
            progressSection(width: geometry.size.width * 0.6)
            
            Spacer()
        }
        .padding(.horizontal, 40)
    }
    
    private func horizontalLayout(in geometry: GeometryProxy) -> some View {
        HStack(spacing: 80) {
            // Left section
            VStack(spacing: 30) {
                MonarchSimpleLogo()
                    .frame(width: 60, height: 60)
                
                Text("Monarch")
                    .font(.system(size: 24, weight: .light, design: .default))
                    .foregroundColor(.white)
                    .tracking(2)
            }
            
            // Right section
            progressSection(width: geometry.size.width * 0.3)
            
            Spacer()
        }
        .padding(.horizontal, 60)
    }
    
    private func progressSection(width: CGFloat) -> some View {
        VStack(spacing: 30) {
            // Simple loading text
            Text("Loading")
                .font(.system(size: 16, weight: .medium, design: .default))
                .foregroundColor(.white.opacity(0.7))
                .tracking(1)
            
            // Progress percentage
            Text("\(progressPercentage)%")
                .font(.system(size: 32, weight: .light, design: .default))
                .foregroundColor(.white)
            
            // Simple progress bar
            MonarchSimpleProgressBar(value: progress)
                .frame(width: width, height: 2)
        }
        .padding(40)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
        )
    }
}

// MARK: - Simple Logo

struct MonarchSimpleLogo: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Simple circle
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                .frame(width: 60, height: 60)
            
            // Inner circle
            Circle()
                .stroke(Color.white, lineWidth: 2)
                .frame(width: 40, height: 40)
                .rotationEffect(.degrees(rotation))
                .animation(.linear(duration: 2).repeatForever(autoreverses: false), value: rotation)
            
            // Center dot
            Circle()
                .fill(Color.white)
                .frame(width: 6, height: 6)
        }
        .onAppear {
            rotation = 360
        }
    }
}

// MARK: - Simple Progress Bar

struct MonarchSimpleProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(height: geometry.size.height)
                
                // Progress
                Rectangle()
                    .fill(Color.white)
                    .frame(width: CGFloat(value) * geometry.size.width, height: geometry.size.height)
                    .animation(.easeInOut(duration: 0.3), value: value)
            }
        }
    }
}

// MARK: - Background Views

extension MonarchLoadingOverlay where Background == MonarchBackground {
    init(progress: Double) {
        self.init(progress: progress) { MonarchBackground() }
    }
}

struct MonarchBackground: View, MonarchBackgroundProviding {
    func makeBackground() -> some View {
        ZStack {
            // Simple gradient background
            LinearGradient(
                colors: [
                    Color(hex: "#1f1f1f"),
                    Color(hex: "#1с2с1с"),
                    Color(hex: "#1f1f1f")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Subtle pattern
            MonarchSubtlePattern()
        }
    }
    
    var body: some View {
        makeBackground()
    }
}

// MARK: - Subtle Pattern

struct MonarchSubtlePattern: View {
    var body: some View {
        Canvas { context, size in
            let gridSize: CGFloat = 60
            let strokeColor = Color.white.opacity(0.03)
            
            // Vertical lines
            for x in stride(from: 0, through: size.width, by: gridSize) {
                let path = Path { p in
                    p.move(to: CGPoint(x: x, y: 0))
                    p.addLine(to: CGPoint(x: x, y: size.height))
                }
                context.stroke(path, with: .color(strokeColor), lineWidth: 0.5)
            }
            
            // Horizontal lines
            for y in stride(from: 0, through: size.height, by: gridSize) {
                let path = Path { p in
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: size.width, y: y))
                }
                context.stroke(path, with: .color(strokeColor), lineWidth: 0.5)
            }
        }
    }
}

// MARK: - Previews

#Preview("Vertical") {
    MonarchLoadingOverlay(progress: 0.75)
}

#Preview("Horizontal") {
    MonarchLoadingOverlay(progress: 0.75)
        .previewInterfaceOrientation(.landscapeRight)
}

