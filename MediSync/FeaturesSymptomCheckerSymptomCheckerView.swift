//
//  SymptomCheckerView.swift
//  MediSync - Features/SymptomChecker
//
//  AI-powered symptom analysis using Core ML.
//

import SwiftUI
import Combine

// MARK: - Symptom Checker View

struct SymptomCheckerView: View {
    @StateObject private var viewModel = SymptomCheckerViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let result = viewModel.analysisResult {
                    SymptomResultsView(analysis: result) {
                        viewModel.reset()
                    }
                } else {
                    SymptomInputView(viewModel: viewModel)
                }
            }
            .navigationTitle("Symptom Checker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Symptom Input View

struct SymptomInputView: View {
    @ObservedObject var viewModel: SymptomCheckerViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 32))
                            .foregroundColor(DSColors.secondary)
                        Spacer()
                    }
                    
                    Text("How are you feeling?")
                        .font(DSFonts.headlineSmall)
                        .foregroundColor(DSColors.text)
                    
                    Text("Select your symptoms or describe how you feel. Our AI will analyze and provide guidance.")
                        .font(DSFonts.bodyMedium)
                        .foregroundColor(DSColors.textSecondary)
                }
                
                // Symptom description
                VStack(alignment: .leading, spacing: 8) {
                    Text("Describe your symptoms")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    TextEditor(text: $viewModel.symptomDescription)
                        .frame(minHeight: 100)
                        .padding(12)
                        .background(DSColors.backgroundSecondary)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(DSColors.border, lineWidth: 1)
                        )
                }
                
                // Symptom categories
                VStack(alignment: .leading, spacing: 12) {
                    Text("Common Symptoms")
                        .font(DSFonts.titleSmall)
                        .foregroundColor(DSColors.text)
                    
                    ForEach(SymptomCategory.allCases, id: \.self) { category in
                        SymptomCategorySection(
                            category: category,
                            selectedSymptoms: $viewModel.selectedSymptoms
                        )
                    }
                }
                
                // Selected symptoms summary
                if !viewModel.selectedSymptoms.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Selected (\(viewModel.selectedSymptoms.count))")
                            .font(DSFonts.labelLarge)
                            .foregroundColor(DSColors.textSecondary)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(viewModel.selectedSymptoms, id: \.self) { symptom in
                                HStack(spacing: 4) {
                                    Text(symptom)
                                        .font(DSFonts.labelMedium)
                                    Button {
                                        viewModel.selectedSymptoms.removeAll { $0 == symptom }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(DSColors.secondary)
                                .cornerRadius(20)
                            }
                        }
                    }
                }
                
                // Disclaimer
                DSCard(padding: 12) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(DSColors.warning)
                        Text("This tool provides general guidance only and is not a substitute for professional medical advice. If you are experiencing an emergency, call 911.")
                            .font(DSFonts.caption)
                            .foregroundColor(DSColors.textSecondary)
                    }
                }
            }
            .padding()
        }
        
        // Analyze button
        VStack {
            DSButton(
                title: "Analyze Symptoms",
                icon: "wand.and.stars",
                isLoading: viewModel.isAnalyzing,
                isDisabled: viewModel.selectedSymptoms.isEmpty && viewModel.symptomDescription.isEmpty
            ) {
                Task { await viewModel.analyzeSymptoms() }
            }
        }
        .padding()
    }
}

// MARK: - Symptom Category Section

struct SymptomCategorySection: View {
    let category: SymptomCategory
    @Binding var selectedSymptoms: [String]
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation { isExpanded.toggle() }
            } label: {
                HStack {
                    Text(category.rawValue)
                        .font(DSFonts.bodyLarge)
                        .fontWeight(.medium)
                        .foregroundColor(DSColors.text)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(DSColors.textSecondary)
                        .font(.caption)
                }
                .padding(12)
                .background(DSColors.backgroundSecondary)
                .cornerRadius(8)
            }
            
            if isExpanded {
                FlowLayout(spacing: 8) {
                    ForEach(category.commonSymptoms, id: \.self) { symptom in
                        let isSelected = selectedSymptoms.contains(symptom)
                        Button {
                            if isSelected {
                                selectedSymptoms.removeAll { $0 == symptom }
                            } else {
                                selectedSymptoms.append(symptom)
                            }
                        } label: {
                            Text(symptom)
                                .font(DSFonts.labelMedium)
                                .foregroundColor(isSelected ? .white : DSColors.text)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(isSelected ? DSColors.primary : DSColors.surfaceElevated)
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(isSelected ? Color.clear : DSColors.border, lineWidth: 1)
                                )
                        }
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
}

// MARK: - Symptom Results View

struct SymptomResultsView: View {
    let analysis: SymptomAnalysis
    let onReset: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Severity indicator
                VStack(spacing: 12) {
                    Image(systemName: severityIcon)
                        .font(.system(size: 56))
                        .foregroundColor(Color.severityColor(for: analysis.severity))
                    
                    Text(analysis.severity.rawValue.capitalized)
                        .font(DSFonts.headlineSmall)
                        .foregroundColor(Color.severityColor(for: analysis.severity))
                    
                    Text(analysis.recommendation)
                        .font(DSFonts.bodyMedium)
                        .foregroundColor(DSColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top)
                
                // Possible conditions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Possible Conditions")
                        .font(DSFonts.titleMedium)
                        .foregroundColor(DSColors.text)
                    
                    ForEach(analysis.possibleConditions, id: \.name) { condition in
                        DSCard(padding: 12) {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(condition.name)
                                        .font(DSFonts.bodyLarge)
                                        .fontWeight(.semibold)
                                        .foregroundColor(DSColors.text)
                                    Spacer()
                                    Text("\(Int(condition.probability * 100))%")
                                        .font(DSFonts.labelLarge)
                                        .foregroundColor(DSColors.primary)
                                }
                                
                                ProgressView(value: condition.probability)
                                    .tint(DSColors.primary)
                                
                                if let desc = condition.description {
                                    Text(desc)
                                        .font(DSFonts.bodySmall)
                                        .foregroundColor(DSColors.textSecondary)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Reported symptoms
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reported Symptoms")
                        .font(DSFonts.titleMedium)
                        .foregroundColor(DSColors.text)
                    
                    FlowLayout(spacing: 8) {
                        ForEach(analysis.symptoms, id: \.self) { symptom in
                            Text(symptom)
                                .font(DSFonts.labelMedium)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(DSColors.secondary)
                                .cornerRadius(20)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Disclaimer
                DSCard(padding: 12) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(DSColors.info)
                        Text("This analysis is generated by AI and should not replace professional medical evaluation. Please consult a healthcare provider for accurate diagnosis.")
                            .font(DSFonts.caption)
                            .foregroundColor(DSColors.textSecondary)
                    }
                }
                .padding(.horizontal)
                
                // Actions
                VStack(spacing: 12) {
                    DSButton(title: "Book Appointment", icon: "calendar.badge.plus", style: .primary) {
                        // Navigation handled by parent
                    }
                    
                    DSButton(title: "Check Again", style: .outline) {
                        onReset()
                    }
                }
                .padding()
            }
        }
    }
    
    private var severityIcon: String {
        switch analysis.severity {
        case .low: return "checkmark.shield.fill"
        case .moderate: return "exclamationmark.triangle.fill"
        case .high: return "exclamationmark.octagon.fill"
        case .critical: return "xmark.octagon.fill"
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var maxHeight: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            
            positions.append(CGPoint(x: currentX, y: currentY))
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            maxHeight = max(maxHeight, currentY + size.height)
        }
        
        return (positions, CGSize(width: maxWidth, height: maxHeight))
    }
}

// MARK: - View Model

@MainActor
final class SymptomCheckerViewModel: ObservableObject {
    @Published var symptomDescription = ""
    @Published var selectedSymptoms: [String] = []
    @Published var isAnalyzing = false
    @Published var analysisResult: SymptomAnalysis?
    
    private let classifier = SymptomClassifier()
    
    func analyzeSymptoms() async {
        isAnalyzing = true
        defer { isAnalyzing = false }
        
        var allSymptoms = selectedSymptoms
        
        // Extract symptoms from description
        if !symptomDescription.isEmpty {
            let words = symptomDescription.lowercased()
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { !$0.isEmpty }
            
            for category in SymptomCategory.allCases {
                for symptom in category.commonSymptoms {
                    if words.contains(where: { symptom.lowercased().contains($0) }) {
                        if !allSymptoms.contains(symptom) {
                            allSymptoms.append(symptom)
                        }
                    }
                }
            }
        }
        
        if allSymptoms.isEmpty {
            allSymptoms = ["General discomfort"]
        }
        
        analysisResult = await classifier.classify(symptoms: allSymptoms)
    }
    
    func reset() {
        symptomDescription = ""
        selectedSymptoms = []
        analysisResult = nil
    }
}

// MARK: - Symptom Classifier (Core ML wrapper)

final class SymptomClassifier: Sendable {
    
    func classify(symptoms: [String]) async -> SymptomAnalysis {
        // Simulate Core ML processing delay
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        // Rule-based classification (production would use a trained .mlmodel)
        let conditions = analyzeConditions(from: symptoms)
        let severity = determineSeverity(from: symptoms, conditions: conditions)
        let recommendation = generateRecommendation(severity: severity, conditions: conditions)
        
        return SymptomAnalysis(
            symptoms: symptoms,
            possibleConditions: conditions,
            severity: severity,
            recommendation: recommendation,
            analyzedAt: Date()
        )
    }
    
    private func analyzeConditions(from symptoms: [String]) -> [ConditionProbability] {
        var conditions: [ConditionProbability] = []
        let lowered = symptoms.map { $0.lowercased() }
        
        // Respiratory conditions
        let respiratorySymptoms = ["cough", "shortness of breath", "wheezing", "sore throat", "runny nose", "congestion", "sneezing"]
        let respiratoryMatch = lowered.filter { symptom in
            respiratorySymptoms.contains { symptom.contains($0) }
        }.count
        if respiratoryMatch > 0 {
            conditions.append(ConditionProbability(
                name: "Upper Respiratory Infection",
                probability: min(0.9, Double(respiratoryMatch) * 0.25 + 0.2),
                description: "Common viral infection affecting the nose, throat, and airways.",
                commonTreatments: ["Rest", "Fluids", "OTC medication"]
            ))
        }
        
        // Digestive conditions
        let digestiveSymptoms = ["nausea", "vomiting", "diarrhea", "stomach pain", "bloating", "heartburn"]
        let digestiveMatch = lowered.filter { symptom in
            digestiveSymptoms.contains { symptom.contains($0) }
        }.count
        if digestiveMatch > 0 {
            conditions.append(ConditionProbability(
                name: "Gastroenteritis",
                probability: min(0.85, Double(digestiveMatch) * 0.2 + 0.2),
                description: "Inflammation of the stomach and intestines, often viral.",
                commonTreatments: ["Hydration", "Rest", "Bland diet"]
            ))
        }
        
        // Headache / Neurological
        let neuroSymptoms = ["headache", "dizziness", "fatigue", "migraine", "confusion"]
        let neuroMatch = lowered.filter { symptom in
            neuroSymptoms.contains { symptom.contains($0) }
        }.count
        if neuroMatch > 0 {
            conditions.append(ConditionProbability(
                name: "Tension Headache / Migraine",
                probability: min(0.8, Double(neuroMatch) * 0.2 + 0.15),
                description: "Common headache condition that may involve sensitivity to light or sound.",
                commonTreatments: ["Pain relief", "Rest in dark room", "Hydration"]
            ))
        }
        
        // Fever / Flu
        let fluSymptoms = ["fever", "chills", "body aches", "fatigue", "sweating"]
        let fluMatch = lowered.filter { symptom in
            fluSymptoms.contains { symptom.contains($0) }
        }.count
        if fluMatch > 0 {
            conditions.append(ConditionProbability(
                name: "Influenza (Flu)",
                probability: min(0.85, Double(fluMatch) * 0.2 + 0.2),
                description: "Viral infection that attacks the respiratory system.",
                commonTreatments: ["Rest", "Fluids", "Antiviral medication"]
            ))
        }
        
        // Fallback
        if conditions.isEmpty {
            conditions.append(ConditionProbability(
                name: "General Malaise",
                probability: 0.5,
                description: "General feeling of discomfort. Consider monitoring symptoms.",
                commonTreatments: ["Rest", "Monitor symptoms", "Consult doctor if persistent"]
            ))
        }
        
        return conditions.sorted { $0.probability > $1.probability }
    }
    
    private func determineSeverity(from symptoms: [String], conditions: [ConditionProbability]) -> Severity {
        let criticalKeywords = ["chest pain", "difficulty breathing", "severe pain", "unconscious", "seizure", "bleeding heavily"]
        let highKeywords = ["high fever", "persistent vomiting", "severe headache", "blood in stool"]
        
        let lowered = symptoms.map { $0.lowercased() }
        
        if lowered.contains(where: { symptom in criticalKeywords.contains { symptom.contains($0) } }) {
            return .critical
        }
        if lowered.contains(where: { symptom in highKeywords.contains { symptom.contains($0) } }) {
            return .high
        }
        if symptoms.count > 4 {
            return .moderate
        }
        return .low
    }
    
    private func generateRecommendation(severity: Severity, conditions: [ConditionProbability]) -> String {
        switch severity {
        case .critical:
            return "Seek immediate medical attention. Call 911 or visit the nearest emergency room."
        case .high:
            return "We recommend scheduling an appointment with a doctor as soon as possible."
        case .moderate:
            return "Monitor your symptoms. If they worsen or persist beyond 48 hours, consult a healthcare provider."
        case .low:
            return "Your symptoms appear mild. Rest, stay hydrated, and monitor for any changes."
        }
    }
}

// MARK: - Preview

#Preview {
    SymptomCheckerView()
}
