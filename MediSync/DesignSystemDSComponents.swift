//
//  DSComponents.swift
//  MediSync - Design System Components
//
//  Reusable UI components: DSButton, DSCard, DSTextField
//

import SwiftUI

// MARK: - DSButton

struct DSButton: View {
    enum Style {
        case primary, secondary, destructive, outline
    }
    
    enum Size {
        case small, medium, large
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 48
            case .large: return 56
            }
        }
        
        var font: Font {
            switch self {
            case .small: return DSFonts.labelLarge
            case .medium: return DSFonts.bodyLarge
            case .large: return DSFonts.titleSmall
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 16
            case .medium: return 24
            case .large: return 32
            }
        }
    }
    
    let title: String
    var icon: String? = nil
    var style: Style = .primary
    var size: Size = .medium
    var isFullWidth: Bool = true
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: foregroundColor))
                        .scaleEffect(0.8)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(size.font)
                    }
                    Text(title)
                        .font(size.font)
                        .fontWeight(.semibold)
                }
            }
            .foregroundColor(foregroundColor)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(backgroundColor)
            .cornerRadius(size.height / 2)
            .overlay(
                RoundedRectangle(cornerRadius: size.height / 2)
                    .stroke(borderColor, lineWidth: style == .outline ? 2 : 0)
            )
        }
        .disabled(isDisabled || isLoading)
        .opacity(isDisabled ? 0.5 : 1.0)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary: return DSColors.primary
        case .secondary: return DSColors.secondary
        case .destructive: return DSColors.error
        case .outline: return Color.clear
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary, .secondary, .destructive: return .white
        case .outline: return DSColors.primary
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .outline: return DSColors.primary
        default: return Color.clear
        }
    }
}

// MARK: - DSCard

struct DSCard<Content: View>: View {
    var padding: CGFloat = 16
    var cornerRadius: CGFloat = 16
    var showShadow: Bool = true
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        content()
            .padding(padding)
            .background(DSColors.surfaceElevated)
            .cornerRadius(cornerRadius)
            .shadow(
                color: showShadow ? .black.opacity(0.06) : .clear,
                radius: showShadow ? 8 : 0,
                y: showShadow ? 4 : 0
            )
    }
}

// MARK: - DSTextField

struct DSTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var errorMessage: String? = nil
    
    @State private var isSecureVisible = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(isFocused ? DSColors.primary : DSColors.textSecondary)
                        .frame(width: 20)
                }
                
                if isSecure && !isSecureVisible {
                    SecureField(placeholder, text: $text)
                        .focused($isFocused)
                        .textInputAutocapitalization(autocapitalization)
                } else {
                    TextField(placeholder, text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                }
                
                if isSecure {
                    Button {
                        isSecureVisible.toggle()
                    } label: {
                        Image(systemName: isSecureVisible ? "eye.slash" : "eye")
                            .foregroundColor(DSColors.textSecondary)
                    }
                }
            }
            .font(DSFonts.bodyLarge)
            .padding()
            .background(DSColors.backgroundSecondary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        errorMessage != nil ? DSColors.error :
                            isFocused ? DSColors.primary : Color.clear,
                        lineWidth: 1.5
                    )
            )
            
            if let error = errorMessage {
                Text(error)
                    .font(DSFonts.caption)
                    .foregroundColor(DSColors.error)
                    .padding(.leading, 4)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(placeholder)
    }
}

// MARK: - DSLoadingView

struct DSLoadingView: View {
    var message: String = "Loading..."
    
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text(message)
                .font(DSFonts.bodyMedium)
                .foregroundColor(DSColors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel(message)
    }
}

// MARK: - Preview

#Preview("DSButton") {
    VStack(spacing: 16) {
        DSButton(title: "Primary", style: .primary) {}
        DSButton(title: "Secondary", icon: "calendar", style: .secondary) {}
        DSButton(title: "Destructive", style: .destructive) {}
        DSButton(title: "Outline", style: .outline) {}
        DSButton(title: "Loading", isLoading: true) {}
    }
    .padding()
}

#Preview("DSCard") {
    DSCard {
        VStack(alignment: .leading) {
            Text("Card Title").font(DSFonts.titleMedium)
            Text("Card content goes here").font(DSFonts.bodyMedium)
        }
    }
    .padding()
}
