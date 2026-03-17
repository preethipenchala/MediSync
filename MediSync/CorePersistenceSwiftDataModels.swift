//
//  SwiftDataModels.swift
//  MedSync Pro - Persistence Layer (iOS 17+)
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import SwiftData

// MARK: - SwiftData Models (iOS 17+)

@available(iOS 17.0, *)
@Model
final class PatientDataModel {
    @Attribute(.unique) var id: UUID
    var fullName: String
    var email: String
    var phone: String
    var dateOfBirth: Date
    var genderRaw: String
    var bloodTypeRaw: String?
    var allergies: [String]
    var avatarURLString: String?
    var insuranceId: String?
    
    // Relationships
    @Relationship(deleteRule: .cascade) var appointments: [AppointmentDataModel]?
    @Relationship(deleteRule: .cascade) var vitals: [VitalReadingDataModel]?
    @Relationship(deleteRule: .cascade) var prescriptions: [PrescriptionDataModel]?
    
    init(from patient: Patient) {
        self.id = patient.id
        self.fullName = patient.fullName
        self.email = patient.email
        self.phone = patient.phone
        self.dateOfBirth = patient.dateOfBirth
        self.genderRaw = patient.gender.rawValue
        self.bloodTypeRaw = patient.bloodType?.rawValue
        self.allergies = patient.allergies
        self.avatarURLString = patient.avatarURL?.absoluteString
        self.insuranceId = patient.insuranceId
    }
}

@available(iOS 17.0, *)
@Model
final class AppointmentDataModel {
    @Attribute(.unique) var id: UUID
    var patientId: UUID
    var doctorId: UUID
    var doctorName: String
    var specialization: String
    var scheduledAt: Date
    var duration: TimeInterval
    var typeRaw: String
    var statusRaw: String
    var meetingURLString: String?
    var notes: String?
    
    init(from appointment: Appointment) {
        self.id = appointment.id
        self.patientId = appointment.patientId
        self.doctorId = appointment.doctorId
        self.doctorName = appointment.doctorName
        self.specialization = appointment.specialization
        self.scheduledAt = appointment.scheduledAt
        self.duration = appointment.duration
        self.typeRaw = appointment.type.rawValue
        self.statusRaw = appointment.status.rawValue
        self.meetingURLString = appointment.meetingURL?.absoluteString
        self.notes = appointment.notes
    }
}

@available(iOS 17.0, *)
@Model
final class VitalReadingDataModel {
    @Attribute(.unique) var id: UUID
    var typeRaw: String
    var value: Double
    var unit: String
    var timestamp: Date
    var sourceRaw: String
    var notes: String?
    
    init(from reading: VitalReading) {
        self.id = reading.id
        self.typeRaw = reading.type.rawValue
        self.value = reading.value
        self.unit = reading.unit
        self.timestamp = reading.timestamp
        self.sourceRaw = reading.source.rawValue
        self.notes = reading.notes
    }
}

@available(iOS 17.0, *)
@Model
final class PrescriptionDataModel {
    @Attribute(.unique) var id: UUID
    var doctorId: UUID
    var doctorName: String
    var issuedAt: Date
    var diagnosis: String
    var notes: String?
    var refillsRemaining: Int
    
    @Relationship(deleteRule: .cascade) var medications: [MedicationDataModel]?
    
    init(from prescription: Prescription) {
        self.id = prescription.id
        self.doctorId = prescription.doctorId
        self.doctorName = prescription.doctorName
        self.issuedAt = prescription.issuedAt
        self.diagnosis = prescription.diagnosis
        self.notes = prescription.notes
        self.refillsRemaining = prescription.refillsRemaining
    }
}

@available(iOS 17.0, *)
@Model
final class MedicationDataModel {
    @Attribute(.unique) var id: UUID
    var name: String
    var dosage: String
    var frequency: String
    var duration: String
    var instructions: String?
    var startDate: Date
    var endDate: Date?
    var reminderEnabled: Bool
    
    init(from medication: Medication) {
        self.id = medication.id
        self.name = medication.name
        self.dosage = medication.dosage
        self.frequency = medication.frequency
        self.duration = medication.duration
        self.instructions = medication.instructions
        self.startDate = medication.startDate
        self.endDate = medication.endDate
        self.reminderEnabled = medication.reminderEnabled
    }
}
