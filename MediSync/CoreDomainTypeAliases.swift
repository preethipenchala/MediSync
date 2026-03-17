//
//  TypeAliases.swift
//  MedSync Pro - Core Domain
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Type Aliases
//
// These type aliases resolve ambiguities between domain models and SwiftData persistence models.
// Import this file in any view or view model that uses domain types to avoid "ambiguous type" errors.

typealias DomainPatient = Patient
typealias DomainAppointment = Appointment
typealias DomainVitalReading = VitalReading
typealias DomainVitalType = VitalType
typealias DomainVitalSource = VitalSource
typealias DomainVitalStatus = VitalStatus
typealias DomainPrescription = Prescription
typealias DomainMedication = Medication
typealias DomainDoctor = Doctor
typealias DomainAppointmentType = AppointmentType
typealias DomainAppointmentStatus = AppointmentStatus
typealias DomainGender = Gender
typealias DomainBloodType = BloodType
typealias DomainEmergencyContact = EmergencyContact
