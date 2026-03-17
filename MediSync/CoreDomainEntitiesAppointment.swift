//
//  Appointment.swift
//  MedSync Pro - Core Domain Models
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import SwiftUI

// MARK: - Appointment

struct Appointment: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var patientId: UUID
    var doctorId: UUID
    var doctorName: String
    var doctorAvatarURL: URL?
    var specialization: String
    var scheduledAt: Date
    var duration: TimeInterval
    var type: AppointmentType
    var status: AppointmentStatus
    var meetingURL: URL?
    var notes: String?
    var prescriptionId: UUID?
    var location: String?
    var rating: Double?
    
    init(
        id: UUID = UUID(),
        patientId: UUID,
        doctorId: UUID,
        doctorName: String,
        doctorAvatarURL: URL? = nil,
        specialization: String,
        scheduledAt: Date,
        duration: TimeInterval = 1800, // 30 minutes default
        type: AppointmentType,
        status: AppointmentStatus,
        meetingURL: URL? = nil,
        notes: String? = nil,
        prescriptionId: UUID? = nil,
        location: String? = nil,
        rating: Double? = nil
    ) {
        self.id = id
        self.patientId = patientId
        self.doctorId = doctorId
        self.doctorName = doctorName
        self.doctorAvatarURL = doctorAvatarURL
        self.specialization = specialization
        self.scheduledAt = scheduledAt
        self.duration = duration
        self.type = type
        self.status = status
        self.meetingURL = meetingURL
        self.notes = notes
        self.prescriptionId = prescriptionId
        self.location = location
        self.rating = rating
    }
    
    var endTime: Date {
        scheduledAt.addingTimeInterval(duration)
    }
    
    var isUpcoming: Bool {
        scheduledAt > Date() && (status == .upcoming || status == .inProgress)
    }
    
    var isPast: Bool {
        scheduledAt < Date() || status == .completed || status == .cancelled
    }
}

// MARK: - Appointment Type

enum AppointmentType: String, Codable, CaseIterable, Sendable {
    case inPerson = "In-Person"
    case video = "Video Call"
    case chat = "Chat"
    
    var icon: String {
        switch self {
        case .inPerson: return "building.2.fill"
        case .video: return "video.fill"
        case .chat: return "message.fill"
        }
    }
    
    // Return a SwiftUI Color instead of a string asset name
    var color: Color {
        switch self {
        case .inPerson: return Color.blue
        case .video: return Color.green
        case .chat: return Color.purple
        }
    }
}

// MARK: - Appointment Status

enum AppointmentStatus: String, Codable, CaseIterable, Sendable {
    case upcoming = "Upcoming"
    case inProgress = "In Progress"
    case completed = "Completed"
    case cancelled = "Cancelled"
    case noShow = "No Show"
    
    var icon: String {
        switch self {
        case .upcoming: return "clock.fill"
        case .inProgress: return "play.circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        case .noShow: return "exclamationmark.triangle.fill"
        }
    }
    
    // Return a SwiftUI Color instead of an asset name string
    var color: Color {
        switch self {
        case .upcoming: return Color.blue
        case .inProgress: return Color.green
        case .completed: return Color.gray
        case .cancelled: return Color.red
        case .noShow: return Color.orange
        }
    }
}

// MARK: - Doctor (Supporting Model)

struct Doctor: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var fullName: String
    var specialization: String
    var qualifications: [String]
    var experience: Int // years
    var rating: Double
    var reviewCount: Int
    var avatarURL: URL?
    var bio: String?
    var availableSlots: [Date]
    var consultationFee: Double
    var languages: [String]
    
    init(
        id: UUID = UUID(),
        fullName: String,
        specialization: String,
        qualifications: [String],
        experience: Int,
        rating: Double,
        reviewCount: Int,
        avatarURL: URL? = nil,
        bio: String? = nil,
        availableSlots: [Date] = [],
        consultationFee: Double,
        languages: [String] = ["English"]
    ) {
        self.id = id
        self.fullName = fullName
        self.specialization = specialization
        self.qualifications = qualifications
        self.experience = experience
        self.rating = rating
        self.reviewCount = reviewCount
        self.avatarURL = avatarURL
        self.bio = bio
        self.availableSlots = availableSlots
        self.consultationFee = consultationFee
        self.languages = languages
    }
}

// MARK: - Mock Data

extension Appointment {
    static let mockAppointment = Appointment(
        patientId: UUID(),
        doctorId: UUID(),
        doctorName: "Dr. Sarah Johnson",
        specialization: "Cardiologist",
        scheduledAt: Calendar.current.date(byAdding: .day, value: 2, to: Date())!,
        type: .video,
        status: .upcoming,
        meetingURL: URL(string: "https://meet.medsync.com/abc123"),
        notes: "Follow-up consultation for blood pressure"
    )
    
    static let mockAppointments: [Appointment] = [
        Appointment(
            patientId: UUID(),
            doctorId: UUID(),
            doctorName: "Dr. Sarah Johnson",
            specialization: "Cardiologist",
            scheduledAt: Calendar.current.date(byAdding: .day, value: 2, to: Date())!,
            type: .video,
            status: .upcoming,
            notes: "Follow-up consultation"
        ),
        Appointment(
            patientId: UUID(),
            doctorId: UUID(),
            doctorName: "Dr. Michael Chen",
            specialization: "General Physician",
            scheduledAt: Calendar.current.date(byAdding: .day, value: 5, to: Date())!,
            type: .inPerson,
            status: .upcoming,
            location: "MedSync Clinic, 123 Health St"
        ),
        Appointment(
            patientId: UUID(),
            doctorId: UUID(),
            doctorName: "Dr. Emily Roberts",
            specialization: "Dermatologist",
            scheduledAt: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
            type: .video,
            status: .completed,
            rating: 4.5
        )
    ]
}

extension Doctor {
    static let mockDoctor = Doctor(
        fullName: "Dr. Sarah Johnson",
        specialization: "Cardiologist",
        qualifications: ["MD", "FACC"],
        experience: 12,
        rating: 4.8,
        reviewCount: 234,
        bio: "Board-certified cardiologist with over 12 years of experience in treating heart conditions.",
        consultationFee: 150.0
    )
    
    static let mockDoctors: [Doctor] = [
        Doctor(
            fullName: "Dr. Sarah Johnson",
            specialization: "Cardiologist",
            qualifications: ["MD", "FACC"],
            experience: 12,
            rating: 4.8,
            reviewCount: 234,
            consultationFee: 150.0
        ),
        Doctor(
            fullName: "Dr. Michael Chen",
            specialization: "General Physician",
            qualifications: ["MD", "ABFM"],
            experience: 8,
            rating: 4.6,
            reviewCount: 189,
            consultationFee: 100.0
        ),
        Doctor(
            fullName: "Dr. Emily Roberts",
            specialization: "Dermatologist",
            qualifications: ["MD", "FAAD"],
            experience: 10,
            rating: 4.9,
            reviewCount: 312,
            consultationFee: 120.0
        ),
        Doctor(
            fullName: "Dr. James Williams",
            specialization: "Psychiatrist",
            qualifications: ["MD", "FAPA"],
            experience: 15,
            rating: 4.7,
            reviewCount: 156,
            consultationFee: 180.0
        ),
        Doctor(
            fullName: "Dr. Lisa Anderson",
            specialization: "Pediatrician",
            qualifications: ["MD", "FAAP"],
            experience: 9,
            rating: 4.9,
            reviewCount: 278,
            consultationFee: 110.0
        )
    ]
}

// MARK: - Specialization

enum MedicalSpecialization: String, CaseIterable, Codable, Sendable {
    case cardiology = "Cardiology"
    case dermatology = "Dermatology"
    case generalPhysician = "General Physician"
    case gynecology = "Gynecology"
    case neurology = "Neurology"
    case orthopedics = "Orthopedics"
    case pediatrics = "Pediatrics"
    case psychiatry = "Psychiatry"
    case urology = "Urology"
    case ophthalmology = "Ophthalmology"
    
    var icon: String {
        switch self {
        case .cardiology: return "heart.fill"
        case .dermatology: return "hand.raised.fill"
        case .generalPhysician: return "stethoscope"
        case .gynecology: return "person.fill"
        case .neurology: return "brain.head.profile"
        case .orthopedics: return "figure.walk"
        case .pediatrics: return "figure.and.child.holdinghands"
        case .psychiatry: return "brain"
        case .urology: return "cross.case.fill"
        case .ophthalmology: return "eye.fill"
        }
    }
}
