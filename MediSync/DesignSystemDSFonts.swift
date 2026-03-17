//
//  DSFonts.swift
//  MedSync Pro - Design System
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Design System Typography

struct DSFonts {
    // MARK: - Display
    
    static let displayLarge = Font.system(size: 57, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 45, weight: .bold, design: .rounded)
    static let displaySmall = Font.system(size: 36, weight: .bold, design: .rounded)
    
    // MARK: - Headline
    
    static let headlineLarge = Font.system(size: 32, weight: .semibold, design: .rounded)
    static let headlineMedium = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let headlineSmall = Font.system(size: 24, weight: .semibold, design: .rounded)
    
    // MARK: - Title
    
    static let titleLarge = Font.system(size: 22, weight: .medium, design: .rounded)
    static let titleMedium = Font.system(size: 20, weight: .medium, design: .rounded)
    static let titleSmall = Font.system(size: 18, weight: .medium, design: .rounded)
    
    // MARK: - Body
    
    static let bodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySmall = Font.system(size: 13, weight: .regular, design: .default)
    
    // MARK: - Label
    
    static let labelLarge = Font.system(size: 14, weight: .medium, design: .default)
    static let labelMedium = Font.system(size: 12, weight: .medium, design: .default)
    static let labelSmall = Font.system(size: 11, weight: .medium, design: .default)
    
    // MARK: - Caption
    
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    static let captionBold = Font.system(size: 12, weight: .semibold, design: .default)
    
    // MARK: - Monospace (for vitals and medical data)
    
    static let vitalValue = Font.system(size: 32, weight: .bold, design: .rounded).monospacedDigit()
    static let vitalUnit = Font.system(size: 16, weight: .medium, design: .rounded)
}

// MARK: - Text Style Extension

extension View {
    func dsStyle(_ style: DSTextStyle) -> some View {
        self.modifier(DSTextStyleModifier(style: style))
    }
}

enum DSTextStyle {
    case displayLarge
    case displayMedium
    case displaySmall
    case headlineLarge
    case headlineMedium
    case headlineSmall
    case titleLarge
    case titleMedium
    case titleSmall
    case bodyLarge
    case bodyMedium
    case bodySmall
    case labelLarge
    case labelMedium
    case labelSmall
    case caption
    
    var font: Font {
        switch self {
        case .displayLarge: return DSFonts.displayLarge
        case .displayMedium: return DSFonts.displayMedium
        case .displaySmall: return DSFonts.displaySmall
        case .headlineLarge: return DSFonts.headlineLarge
        case .headlineMedium: return DSFonts.headlineMedium
        case .headlineSmall: return DSFonts.headlineSmall
        case .titleLarge: return DSFonts.titleLarge
        case .titleMedium: return DSFonts.titleMedium
        case .titleSmall: return DSFonts.titleSmall
        case .bodyLarge: return DSFonts.bodyLarge
        case .bodyMedium: return DSFonts.bodyMedium
        case .bodySmall: return DSFonts.bodySmall
        case .labelLarge: return DSFonts.labelLarge
        case .labelMedium: return DSFonts.labelMedium
        case .labelSmall: return DSFonts.labelSmall
        case .caption: return DSFonts.caption
        }
    }
    
    var color: Color {
        switch self {
        case .displayLarge, .displayMedium, .displaySmall,
             .headlineLarge, .headlineMedium, .headlineSmall,
             .titleLarge, .titleMedium, .titleSmall,
             .bodyLarge, .bodyMedium, .bodySmall:
            return DSColors.text
        case .labelLarge, .labelMedium, .labelSmall, .caption:
            return DSColors.textSecondary
        }
    }
}

struct DSTextStyleModifier: ViewModifier {
    let style: DSTextStyle
    
    func body(content: Content) -> some View {
        content
            .font(style.font)
            .foregroundColor(style.color)
    }
}
