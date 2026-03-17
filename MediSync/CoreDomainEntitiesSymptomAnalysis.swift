//
//  SymptomAnalysis.swift
//  MedSync Pro - Core Domain Models
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Symptom Analysis

struct SymptomAnalysis: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var symptoms: [String]
    var possibleConditions: [ConditionProbability]
    var severity: Severity
    var recommendation: String
    var analyzedAt: Date
    var duration: String?
    var additionalNotes: String?
    
    init(
        id: UUID = UUID(),
        symptoms: [String],
        possibleConditions: [ConditionProbability],
        severity: Severity,
        recommendation: String,
        analyzedAt: Date = Date(),
        duration: String? = nil,
        additionalNotes: String? = nil
    ) {
        self.id = id
        self.symptoms = symptoms
        self.possibleConditions = possibleConditions
        self.severity = severity
        self.recommendation = recommendation
        self.analyzedAt = analyzedAt
        self.duration = duration
        self.additionalNotes = additionalNotes
    }
    
    var topCondition: ConditionProbability? {
        possibleConditions.max(by: { $0.probability < $1.probability })
    }
    
    var requiresUrgentCare: Bool {
        severity == .critical || severity == .high
    }
}

// MARK: - Condition Probability

struct ConditionProbability: Codable, Sendable, Equatable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var probability: Double
    var description: String?
    var commonTreatments: [String]?
    
    var probabilityPercentage: Int {
        Int(probability * 100)
    }
}

// MARK: - Severity

enum Severity: String, Codable, CaseIterable, Sendable {
    case low = "Low"
    case moderate = "Moderate"
    case high = "High"
    case critical = "Critical"
    
    var color: String {
        switch self {
        case .low: return "green"
        case .moderate: return "yellow"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "info.circle.fill"
        case .moderate: return "exclamationmark.circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .critical: return "exclamationmark.octagon.fill"
        }
    }
    
    var description: String {
        switch self {
        case .low: return "Monitor symptoms, no immediate action required"
        case .moderate: return "Schedule an appointment with your doctor"
        case .high: return "Seek medical attention soon"
        case .critical: return "Seek emergency medical care immediately"
        }
    }
}

// MARK: - Symptom

struct Symptom: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var name: String
    var category: SymptomCategory
    var description: String?
    var intensity: Int // 1-10 scale
    
    init(
        id: UUID = UUID(),
        name: String,
        category: SymptomCategory,
        description: String? = nil,
        intensity: Int = 5
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.description = description
        self.intensity = min(max(intensity, 1), 10)
    }
}

// MARK: - Symptom Category

enum SymptomCategory: String, Codable, CaseIterable, Sendable {
    case respiratory = "Respiratory"
    case digestive = "Digestive"
    case neurological = "Neurological"
    case cardiovascular = "Cardiovascular"
    case musculoskeletal = "Musculoskeletal"
    case dermatological = "Dermatological"
    case psychological = "Psychological"
    case general = "General"
    
    var icon: String {
        switch self {
        case .respiratory: return "lungs.fill"
        case .digestive: return "stomach"
        case .neurological: return "brain.head.profile"
        case .cardiovascular: return "heart.fill"
        case .musculoskeletal: return "figure.walk"
        case .dermatological: return "hand.raised.fill"
        case .psychological: return "brain"
        case .general: return "person.fill"
        }
    }
    
    var commonSymptoms: [String] {
        switch self {
        case .respiratory:
            return ["Cough", "Shortness of breath", "Chest pain", "Wheezing", "Sore throat"]
        case .digestive:
            return ["Nausea", "Vomiting", "Diarrhea", "Abdominal pain", "Constipation"]
        case .neurological:
            return ["Headache", "Dizziness", "Numbness", "Confusion", "Memory loss"]
        case .cardiovascular:
            return ["Chest pain", "Palpitations", "Irregular heartbeat", "Swelling"]
        case .musculoskeletal:
            return ["Joint pain", "Muscle pain", "Back pain", "Stiffness", "Weakness"]
        case .dermatological:
            return ["Rash", "Itching", "Redness", "Swelling", "Lesions"]
        case .psychological:
            return ["Anxiety", "Depression", "Insomnia", "Mood swings", "Stress"]
        case .general:
            return ["Fatigue", "Fever", "Weight loss", "Night sweats", "Loss of appetite"]
        }
    }
}

// MARK: - Mock Data

extension SymptomAnalysis {
    static let mockAnalysis = SymptomAnalysis(
        symptoms: ["Headache", "Fever", "Fatigue"],
        possibleConditions: [
            ConditionProbability(
                name: "Common Cold",
                probability: 0.75,
                description: "A viral infection of the upper respiratory tract",
                commonTreatments: ["Rest", "Hydration", "Over-the-counter pain relievers"]
            ),
            ConditionProbability(
                name: "Influenza",
                probability: 0.65,
                description: "A viral infection affecting the respiratory system",
                commonTreatments: ["Antiviral medications", "Rest", "Fluids"]
            ),
            ConditionProbability(
                name: "Migraine",
                probability: 0.45,
                description: "A neurological condition causing severe headaches",
                commonTreatments: ["Pain medication", "Rest in dark room", "Prescription medication"]
            )
        ],
        severity: .moderate,
        recommendation: "Based on your symptoms, you may have a common cold or flu. Rest, stay hydrated, and monitor your symptoms. If they worsen or persist for more than a week, consult a healthcare provider.",
        duration: "2 days"
    )
    
    static let mockAnalyses: [SymptomAnalysis] = [
        SymptomAnalysis(
            symptoms: ["Headache", "Fever", "Fatigue"],
            possibleConditions: [
                ConditionProbability(name: "Common Cold", probability: 0.75),
                ConditionProbability(name: "Influenza", probability: 0.65)
            ],
            severity: .moderate,
            recommendation: "Rest and stay hydrated. Monitor symptoms.",
            duration: "2 days"
        ),
        SymptomAnalysis(
            symptoms: ["Chest pain", "Shortness of breath"],
            possibleConditions: [
                ConditionProbability(name: "Anxiety", probability: 0.60),
                ConditionProbability(name: "Asthma", probability: 0.55)
            ],
            severity: .high,
            recommendation: "Seek medical attention to rule out serious conditions.",
            duration: "1 hour"
        )
    ]
}

extension Symptom {
    static let commonSymptoms: [Symptom] = [
        Symptom(name: "Fever", category: .general, intensity: 5),
        Symptom(name: "Headache", category: .neurological, intensity: 6),
        Symptom(name: "Cough", category: .respiratory, intensity: 4),
        Symptom(name: "Fatigue", category: .general, intensity: 7),
        Symptom(name: "Nausea", category: .digestive, intensity: 5),
        Symptom(name: "Chest pain", category: .cardiovascular, intensity: 8),
        Symptom(name: "Shortness of breath", category: .respiratory, intensity: 7),
        Symptom(name: "Dizziness", category: .neurological, intensity: 5),
        Symptom(name: "Abdominal pain", category: .digestive, intensity: 6),
        Symptom(name: "Rash", category: .dermatological, intensity: 4)
    ]
}
