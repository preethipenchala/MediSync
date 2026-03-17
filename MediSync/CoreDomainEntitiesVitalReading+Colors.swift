import SwiftUI

// Lightweight color adapters so we don't rely on asset-name lookups at runtime.
// This keeps the original model files untouched while providing Color values
// for views that previously attempted to call `Color(string)`.

extension VitalType {
    var uiColor: Color {
        switch self {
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
}

extension VitalTrend {
    var uiColor: Color {
        switch self {
        case .up: return DSColors.severityLow
        case .down: return DSColors.severityCritical
        case .stable: return Color.gray
        }
    }
}

extension VitalStatus {
    var uiColor: Color {
        switch self {
        case .normal: return DSColors.success
        case .warning: return DSColors.warning
        case .critical: return DSColors.error
        }
    }
}
