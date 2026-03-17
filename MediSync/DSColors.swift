//
//  DSColors.swift
//  MedSync Pro - Design System
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Design System Colors

struct DSColors {
    // MARK: - Primary Colors
    
    static let primary = Color.blue
    static let primaryLight = Color.blue.opacity(0.7)
    static let primaryDark = Color.blue
    
    static let secondary = Color.purple
    static let secondaryLight = Color.purple.opacity(0.7)
    static let secondaryDark = Color.purple
    
    // MARK: - Semantic Colors
    
    static let success = Color.green
    static let warning = Color.orange
    static let error = Color.red
    static let info = Color.blue
    
    // MARK: - Text Colors
    
    static let text = Color.primary
    static let textSecondary = Color.secondary
    static let textTertiary = Color(uiColor: .tertiaryLabel)
    
    // MARK: - Background Colors
    
    static let background = Color(uiColor: .systemBackground)
    static let backgroundSecondary = Color(uiColor: .secondarySystemBackground)
    static let backgroundTertiary = Color(uiColor: .tertiarySystemBackground)
    
    // MARK: - Surface Colors
    
    static let surface = Color(uiColor: .systemBackground)
    static let surfaceElevated = Color(uiColor: .secondarySystemBackground)
    
    // MARK: - Border Colors
    
    static let border = Color(uiColor: .separator)
    static let borderLight = Color(uiColor: .opaqueSeparator)
    
    // MARK: - Health Status Colors
    
    static let heartRate = Color.red
    static let bloodPressure = Color.purple
    static let bloodOxygen = Color.blue
    static let temperature = Color.orange
    static let weight = Color.green
    static let steps = Color.cyan
    static let sleep = Color.indigo
    static let glucose = Color.pink
    
    // MARK: - Severity Colors
    
    static let severityLow = Color.green
    static let severityModerate = Color.yellow
    static let severityHigh = Color.orange
    static let severityCritical = Color.red
}

// MARK: - Color Extensions

extension Color {
    static func vitalColor(for type: VitalType) -> Color {
        switch type {
        case .heartRate: return DSColors.heartRate
        case .bloodPressureSystolic, .bloodPressureDiastolic: return DSColors.bloodPressure
        case .bloodOxygen: return DSColors.bloodOxygen
        case .bodyTemperature: return DSColors.temperature
        case .weight: return DSColors.weight
        case .steps: return DSColors.steps
        case .sleepHours: return DSColors.sleep
        case .bloodGlucose: return DSColors.glucose
        case .respiratoryRate: return Color.teal
        }
    }
    
    static func severityColor(for severity: Severity) -> Color {
        switch severity {
        case .low: return DSColors.severityLow
        case .moderate: return DSColors.severityModerate
        case .high: return DSColors.severityHigh
        case .critical: return DSColors.severityCritical
        }
    }
}
