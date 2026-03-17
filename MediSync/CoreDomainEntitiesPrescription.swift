//
//  Prescription.swift
//  MedSync Pro - Core Domain Models
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Prescription

struct Prescription: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var doctorId: UUID
    var doctorName: String
    var issuedAt: Date
    var medications: [Medication]
    var diagnosis: String
    var notes: String?
    var validUntil: Date?
    var pharmacyName: String?
    var refillsRemaining: Int
    
    init(
        id: UUID = UUID(),
        doctorId: UUID,
        doctorName: String,
        issuedAt: Date = Date(),
        medications: [Medication],
        diagnosis: String,
        notes: String? = nil,
        validUntil: Date? = nil,
        pharmacyName: String? = nil,
        refillsRemaining: Int = 0
    ) {
        self.id = id
        self.doctorId = doctorId
        self.doctorName = doctorName
        self.issuedAt = issuedAt
        self.medications = medications
        self.diagnosis = diagnosis
        self.notes = notes
        self.validUntil = validUntil
        self.pharmacyName = pharmacyName
        self.refillsRemaining = refillsRemaining
    }
    
    var isActive: Bool {
        guard let validUntil = validUntil else { return true }
        return validUntil > Date()
    }
    
    var medicationCount: Int {
        medications.count
    }
}

// MARK: - Medication

struct Medication: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var name: String
    var dosage: String
    var frequency: String
    var duration: String
    var instructions: String?
    var startDate: Date
    var endDate: Date?
    var reminderEnabled: Bool
    var reminderTimes: [Date]
    
    init(
        id: UUID = UUID(),
        name: String,
        dosage: String,
        frequency: String,
        duration: String,
        instructions: String? = nil,
        startDate: Date = Date(),
        endDate: Date? = nil,
        reminderEnabled: Bool = false,
        reminderTimes: [Date] = []
    ) {
        self.id = id
        self.name = name
        self.dosage = dosage
        self.frequency = frequency
        self.duration = duration
        self.instructions = instructions
        self.startDate = startDate
        self.endDate = endDate
        self.reminderEnabled = reminderEnabled
        self.reminderTimes = reminderTimes
    }
    
    var isActive: Bool {
        guard let endDate = endDate else { return true }
        return endDate > Date()
    }
}

// MARK: - Mock Data

extension Prescription {
    static let mockPrescription = Prescription(
        doctorId: UUID(),
        doctorName: "Dr. Sarah Johnson",
        issuedAt: Calendar.current.date(byAdding: .day, value: -15, to: Date())!,
        medications: [
            Medication.mockMedication,
            Medication(
                name: "Aspirin",
                dosage: "81mg",
                frequency: "Once daily",
                duration: "90 days",
                instructions: "Take with food"
            )
        ],
        diagnosis: "Hypertension",
        notes: "Monitor blood pressure daily",
        validUntil: Calendar.current.date(byAdding: .day, value: 75, to: Date()),
        pharmacyName: "MedSync Pharmacy",
        refillsRemaining: 2
    )
    
    static let mockPrescriptions: [Prescription] = [
        Prescription(
            doctorId: UUID(),
            doctorName: "Dr. Sarah Johnson",
            issuedAt: Calendar.current.date(byAdding: .day, value: -15, to: Date())!,
            medications: [
                Medication(
                    name: "Lisinopril",
                    dosage: "10mg",
                    frequency: "Once daily",
                    duration: "90 days",
                    instructions: "Take in the morning"
                )
            ],
            diagnosis: "Hypertension",
            refillsRemaining: 2
        ),
        Prescription(
            doctorId: UUID(),
            doctorName: "Dr. Michael Chen",
            issuedAt: Calendar.current.date(byAdding: .day, value: -30, to: Date())!,
            medications: [
                Medication(
                    name: "Amoxicillin",
                    dosage: "500mg",
                    frequency: "Three times daily",
                    duration: "10 days",
                    instructions: "Take with meals"
                )
            ],
            diagnosis: "Bacterial Infection",
            refillsRemaining: 0
        ),
        Prescription(
            doctorId: UUID(),
            doctorName: "Dr. Emily Roberts",
            issuedAt: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            medications: [
                Medication(
                    name: "Hydrocortisone Cream",
                    dosage: "1%",
                    frequency: "Twice daily",
                    duration: "14 days",
                    instructions: "Apply to affected area"
                )
            ],
            diagnosis: "Eczema",
            refillsRemaining: 1
        )
    ]
}

extension Medication {
    static let mockMedication = Medication(
        name: "Lisinopril",
        dosage: "10mg",
        frequency: "Once daily",
        duration: "90 days",
        instructions: "Take in the morning with or without food",
        reminderEnabled: true,
        reminderTimes: [
            Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
        ]
    )
}
