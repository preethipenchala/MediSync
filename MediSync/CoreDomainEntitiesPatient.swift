//
//  Patient.swift
//  MedSync Pro - Core Domain Models
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Patient

struct Patient: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var fullName: String
    var email: String
    var phone: String
    var dateOfBirth: Date
    var gender: Gender
    var bloodType: BloodType?
    var allergies: [String]
    var emergencyContact: EmergencyContact?
    var avatarURL: URL?
    var insuranceId: String?
    
    init(
        id: UUID = UUID(),
        fullName: String,
        email: String,
        phone: String,
        dateOfBirth: Date,
        gender: Gender,
        bloodType: BloodType? = nil,
        allergies: [String] = [],
        emergencyContact: EmergencyContact? = nil,
        avatarURL: URL? = nil,
        insuranceId: String? = nil
    ) {
        self.id = id
        self.fullName = fullName
        self.email = email
        self.phone = phone
        self.dateOfBirth = dateOfBirth
        self.gender = gender
        self.bloodType = bloodType
        self.allergies = allergies
        self.emergencyContact = emergencyContact
        self.avatarURL = avatarURL
        self.insuranceId = insuranceId
    }
    
    var age: Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 0
    }
}

// MARK: - Gender

enum Gender: String, Codable, CaseIterable, Sendable {
    case male = "Male"
    case female = "Female"
    case other = "Other"
    case preferNotToSay = "Prefer Not to Say"
    
    var icon: String {
        switch self {
        case .male: return "person.fill"
        case .female: return "person.fill"
        case .other: return "person.fill"
        case .preferNotToSay: return "person.fill.questionmark"
        }
    }
}

// MARK: - Blood Type

enum BloodType: String, Codable, CaseIterable, Sendable {
    case aPos = "A+"
    case aNeg = "A-"
    case bPos = "B+"
    case bNeg = "B-"
    case oPos = "O+"
    case oNeg = "O-"
    case abPos = "AB+"
    case abNeg = "AB-"
}

// MARK: - Emergency Contact

struct EmergencyContact: Codable, Sendable, Equatable {
    var name: String
    var relationship: String
    var phone: String
    var email: String?
}

// MARK: - Mock Data

extension Patient {
    static let mockPatient = Patient(
        id: UUID(),
        fullName: "John Doe",
        email: "john.doe@example.com",
        phone: "+1 (555) 123-4567",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -35, to: Date())!,
        gender: .male,
        bloodType: .oPos,
        allergies: ["Penicillin", "Peanuts"],
        emergencyContact: EmergencyContact(
            name: "Jane Doe",
            relationship: "Spouse",
            phone: "+1 (555) 123-4568",
            email: "jane.doe@example.com"
        ),
        insuranceId: "INS-123456789"
    )
    
    static let mockPatients: [Patient] = [
        mockPatient,
        Patient(
            fullName: "Emily Smith",
            email: "emily.smith@example.com",
            phone: "+1 (555) 234-5678",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -28, to: Date())!,
            gender: .female,
            bloodType: .aPos,
            allergies: ["Latex"]
        ),
        Patient(
            fullName: "Michael Johnson",
            email: "michael.j@example.com",
            phone: "+1 (555) 345-6789",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -42, to: Date())!,
            gender: .male,
            bloodType: .bNeg,
            allergies: []
        )
    ]
}
