//
//  DesignSystem.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

// MARK: - Colors
extension Color {
    static let oblivionPrimary = Color(red: 0.2, green: 0.4, blue: 1.0) // Vibrant blue
    static let oblivionSecondary = Color(red: 0.6, green: 0.3, blue: 0.9) // Purple accent
    static let oblivionSuccess = Color(red: 0.2, green: 0.8, blue: 0.4) // Modern green
    static let oblivionWarning = Color(red: 1.0, green: 0.6, blue: 0.2) // Warm orange
    static let oblivionDanger = Color(red: 0.9, green: 0.3, blue: 0.3) // Soft red
    
    // Gradients
    static let primaryGradient = LinearGradient(
        colors: [oblivionPrimary, oblivionSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let successGradient = LinearGradient(
        colors: [oblivionSuccess, Color(red: 0.1, green: 0.7, blue: 0.8)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let warningGradient = LinearGradient(
        colors: [oblivionWarning, Color(red: 1.0, green: 0.4, blue: 0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Card backgrounds
    static let cardBackground = Color(.systemBackground)
    static let cardBorder = Color(.systemGray5)
    static let surfaceBackground = Color(.systemGray6).opacity(0.3)
}

// MARK: - Typography
extension Font {
    static let oblivionLargeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let oblivionTitle = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let oblivionTitle2 = Font.system(size: 22, weight: .semibold, design: .default)
    static let oblivionHeadline = Font.system(size: 17, weight: .semibold, design: .default)
    static let oblivionBody = Font.system(size: 17, weight: .regular, design: .default)
    static let oblivionCaption = Font.system(size: 12, weight: .medium, design: .default)
}

// MARK: - Spacing
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius
enum CornerRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
}

// MARK: - Shadows
extension View {
    func oblivionCardShadow() -> some View {
        self.shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    func oblivionFloatingShadow() -> some View {
        self.shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 8)
    }
}

// MARK: - Custom Modifiers
struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.lg)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.lg)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .oblivionCardShadow()
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.oblivionHeadline)
            .foregroundColor(.white)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.md)
                    .fill(Color.primaryGradient)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .oblivionCardShadow()
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.oblivionBody)
            .foregroundColor(.oblivionPrimary)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.md)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.md)
                            .stroke(Color.oblivionPrimary.opacity(0.3), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Extensions
extension View {
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
    
    func primaryButton() -> some View {
        buttonStyle(PrimaryButtonStyle())
    }
    
    func secondaryButton() -> some View {
        buttonStyle(SecondaryButtonStyle())
    }
    
    func fadeInOnAppear() -> some View {
        self.opacity(0)
            .onAppear {
                withAnimation(.easeIn(duration: 0.5)) {
                    // This will be handled by the parent view
                }
            }
    }
}

// MARK: - Custom Shapes
struct WaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: 0, y: height * 0.7))
        path.addCurve(
            to: CGPoint(x: width, y: height * 0.5),
            control1: CGPoint(x: width * 0.3, y: height * 0.9),
            control2: CGPoint(x: width * 0.7, y: height * 0.1)
        )
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Animated Components
struct PulsingDot: View {
    @State private var isPulsing = false
    let color: Color
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 8, height: 8)
            .scaleEffect(isPulsing ? 1.2 : 1.0)
            .opacity(isPulsing ? 0.6 : 1.0)
            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear {
                isPulsing = true
            }
    }
}

struct BouncyButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .font(.oblivionHeadline)
            .foregroundColor(.white)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.lg)
                    .fill(color)
            )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
        .oblivionFloatingShadow()
    }
}
