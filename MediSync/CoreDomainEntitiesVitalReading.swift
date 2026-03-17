//
//  VitalReading.swift
//  MedSync Pro - Core Domain Models
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Vital Reading

struct VitalReading: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var type: VitalType
    var value: Double
    var unit: String
    var timestamp: Date
    var source: VitalSource
    var notes: String?
    
    init(
        id: UUID = UUID(),
        type: VitalType,
        value: Double,
        unit: String,
        timestamp: Date = Date(),
        source: VitalSource,
        notes: String? = nil
    ) {
        self.id = id
        self.type = type
        self.value = value
        self.unit = unit
        self.timestamp = timestamp
        self.source = source
        self.notes = notes
    }
    
    var isNormal: Bool {
        type.isValueNormal(value)
    }
    
    var status: VitalStatus {
        if type.isValueCritical(value) {
            return .critical
        } else if type.isValueNormal(value) {
            return .normal
        } else {
            return .warning
        }
    }
}

// MARK: - Vital Type

enum VitalType: String, Codable, CaseIterable, Sendable {
    case heartRate = "Heart Rate"
    case bloodPressureSystolic = "Blood Pressure (Systolic)"
    case bloodPressureDiastolic = "Blood Pressure (Diastolic)"
    case bloodOxygen = "Blood Oxygen"
    case bodyTemperature = "Body Temperature"
    case weight = "Weight"
    case steps = "Steps"
    case sleepHours = "Sleep Hours"
    case bloodGlucose = "Blood Glucose"
    case respiratoryRate = "Respiratory Rate"
    
    var icon: String {
        switch self {
        case .heartRate: return "heart.fill"
        case .bloodPressureSystolic, .bloodPressureDiastolic: return "waveform.path.ecg"
        case .bloodOxygen: return "lungs.fill"
        case .bodyTemperature: return "thermometer"
        case .weight: return "scalemass.fill"
        case .steps: return "figure.walk"
        case .sleepHours: return "bed.double.fill"
        case .bloodGlucose: return "drop.fill"
        case .respiratoryRate: return "wind"
        }
    }
    
    var unit: String {
        switch self {
        case .heartRate: return "bpm"
        case .bloodPressureSystolic, .bloodPressureDiastolic: return "mmHg"
        case .bloodOxygen: return "%"
        case .bodyTemperature: return "°F"
        case .weight: return "lbs"
        case .steps: return "steps"
        case .sleepHours: return "hrs"
        case .bloodGlucose: return "mg/dL"
        case .respiratoryRate: return "bpm"
        }
    }
    
    var color: String {
        switch self {
        case .heartRate: return "red"
        case .bloodPressureSystolic, .bloodPressureDiastolic: return "purple"
        case .bloodOxygen: return "blue"
        case .bodyTemperature: return "orange"
        case .weight: return "green"
        case .steps: return "cyan"
        case .sleepHours: return "indigo"
        case .bloodGlucose: return "pink"
        case .respiratoryRate: return "teal"
        }
    }
    
    // Normal ranges for adults
    func isValueNormal(_ value: Double) -> Bool {
        switch self {
        case .heartRate: return value >= 60 && value <= 100
        case .bloodPressureSystolic: return value >= 90 && value <= 120
        case .bloodPressureDiastolic: return value >= 60 && value <= 80
        case .bloodOxygen: return value >= 95 && value <= 100
        case .bodyTemperature: return value >= 97.0 && value <= 99.0
        case .weight: return true // Varies by individual
        case .steps: return value >= 5000 // Recommended daily steps
        case .sleepHours: return value >= 7 && value <= 9
        case .bloodGlucose: return value >= 70 && value <= 100 // Fasting
        case .respiratoryRate: return value >= 12 && value <= 20
        }
    }
    
    func isValueCritical(_ value: Double) -> Bool {
        switch self {
        case .heartRate: return value < 40 || value > 140
        case .bloodPressureSystolic: return value < 70 || value > 180
        case .bloodPressureDiastolic: return value < 40 || value > 120
        case .bloodOxygen: return value < 90
        case .bodyTemperature: return value < 95.0 || value > 103.0
        case .bloodGlucose: return value < 54 || value > 200
        case .respiratoryRate: return value < 8 || value > 30
        default: return false
        }
    }
}

// MARK: - Vital Source

enum VitalSource: String, Codable, CaseIterable, Sendable {
    case manual = "Manual Entry"
    case appleWatch = "Apple Watch"
    case healthKit = "HealthKit"
    case device = "Medical Device"
    
    var icon: String {
        switch self {
        case .manual: return "hand.tap.fill"
        case .appleWatch: return "applewatch"
        case .healthKit: return "heart.text.square.fill"
        case .device: return "sensor.fill"
        }
    }
}

// MARK: - Vital Status

enum VitalStatus: String, Codable, Sendable {
    case normal = "Normal"
    case warning = "Warning"
    case critical = "Critical"
    
    var color: String {
        switch self {
        case .normal: return "green"
        case .warning: return "yellow"
        case .critical: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .normal: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .critical: return "exclamationmark.octagon.fill"
        }
    }
}

// MARK: - Vital Summary

struct VitalSummary: Identifiable, Sendable {
    let id = UUID()
    let type: VitalType
    let currentValue: Double
    let previousValue: Double?
    let readings: [VitalReading]
    let averageValue: Double
    let minValue: Double
    let maxValue: Double
    let trend: VitalTrend
    
    var change: Double? {
        guard let previous = previousValue else { return nil }
        return ((currentValue - previous) / previous) * 100
    }
}

enum VitalTrend: String, Sendable {
    case up = "Up"
    case down = "Down"
    case stable = "Stable"
    
    var icon: String {
        switch self {
        case .up: return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .stable: return "arrow.right"
        }
    }
    
    var color: String {
        switch self {
        case .up: return "green"
        case .down: return "red"
        case .stable: return "gray"
        }
    }
}

// MARK: - Mock Data

extension VitalReading {
    static let mockReading = VitalReading(
        type: .heartRate,
        value: 72,
        unit: "bpm",
        source: .healthKit
    )
    
    static func mockReadings(for type: VitalType, days: Int = 7) -> [VitalReading] {
        var readings: [VitalReading] = []
        let calendar = Calendar.current
        
        for i in 0..<days {
            let date = calendar.date(byAdding: .day, value: -i, to: Date())!
            let value = mockValue(for: type, variation: Double.random(in: -10...10))
            
            readings.append(VitalReading(
                type: type,
                value: value,
                unit: type.unit,
                timestamp: date,
                source: .healthKit
            ))
        }
        
        return readings.reversed()
    }
    
    private static func mockValue(for type: VitalType, variation: Double) -> Double {
        let baseValue: Double
        switch type {
        case .heartRate: baseValue = 72
        case .bloodPressureSystolic: baseValue = 115
        case .bloodPressureDiastolic: baseValue = 75
        case .bloodOxygen: baseValue = 98
        case .bodyTemperature: baseValue = 98.6
        case .weight: baseValue = 165
        case .steps: baseValue = 8500
        case .sleepHours: baseValue = 7.5
        case .bloodGlucose: baseValue = 90
        case .respiratoryRate: baseValue = 16
        }
        return baseValue + variation
    }
}

extension VitalSummary {
    static let mockSummaries: [VitalSummary] = [
        VitalSummary(
            type: .heartRate,
            currentValue: 72,
            previousValue: 75,
            readings: VitalReading.mockReadings(for: .heartRate),
            averageValue: 73,
            minValue: 65,
            maxValue: 85,
            trend: .down
        ),
        VitalSummary(
            type: .bloodOxygen,
            currentValue: 98,
            previousValue: 97,
            readings: VitalReading.mockReadings(for: .bloodOxygen),
            averageValue: 97.5,
            minValue: 96,
            maxValue: 99,
            trend: .up
        ),
        VitalSummary(
            type: .steps,
            currentValue: 9200,
            previousValue: 7800,
            readings: VitalReading.mockReadings(for: .steps),
            averageValue: 8500,
            minValue: 5000,
            maxValue: 12000,
            trend: .up
        ),
        VitalSummary(
            type: .sleepHours,
            currentValue: 7.8,
            previousValue: 7.5,
            readings: VitalReading.mockReadings(for: .sleepHours),
            averageValue: 7.4,
            minValue: 6.2,
            maxValue: 8.5,
            trend: .up
        )
    ]
}
