//
//  AddVitalReadingView.swift
//  MediSync - Features/HealthVitals
//
//  Manual vital reading entry form.
//

import SwiftUI

struct AddVitalReadingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedType: VitalType = .heartRate
    @State private var value: String = ""
    @State private var notes: String = ""
    @State private var date = Date()
    @State private var isSaving = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    private let repository: VitalRepository
    
    init(repository: VitalRepository? = nil) {
        self.repository = repository ?? DependencyContainer.shared.vitalRepository
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Vital Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(VitalType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                }
                
                Section("Value") {
                    HStack {
                        TextField("Enter value", text: $value)
                            .keyboardType(.decimalPad)
                        
                        Text(selectedType.unit)
                            .foregroundColor(DSColors.textSecondary)
                    }
                    
                    // Normal range hint
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(DSColors.info)
                        Text(normalRangeText)
                            .font(DSFonts.caption)
                            .foregroundColor(DSColors.textSecondary)
                    }
                }
                
                Section("Date & Time") {
                    DatePicker("Reading Date", selection: $date, in: ...Date())
                }
                
                Section("Notes (Optional)") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 60)
                }
            }
            .navigationTitle("Add Reading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveReading()
                    }
                    .disabled(value.isEmpty || Double(value) == nil || isSaving)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var normalRangeText: String {
        switch selectedType {
        case .heartRate: return "Normal: 60-100 bpm"
        case .bloodPressureSystolic: return "Normal: 90-120 mmHg"
        case .bloodPressureDiastolic: return "Normal: 60-80 mmHg"
        case .bloodOxygen: return "Normal: 95-100%"
        case .bodyTemperature: return "Normal: 97.0-99.0 °F"
        case .weight: return "Varies by individual"
        case .steps: return "Recommended: 5,000+ daily"
        case .sleepHours: return "Recommended: 7-9 hours"
        case .bloodGlucose: return "Fasting: 70-100 mg/dL"
        case .respiratoryRate: return "Normal: 12-20 breaths/min"
        }
    }
    
    private func saveReading() {
        guard let numericValue = Double(value) else {
            errorMessage = "Please enter a valid number"
            showError = true
            return
        }
        
        isSaving = true
        
        let reading = VitalReading(
            type: selectedType,
            value: numericValue,
            unit: selectedType.unit,
            timestamp: date,
            source: .manual,
            notes: notes.isEmpty ? nil : notes
        )
        
        Task {
            do {
                try await repository.saveVitalReading(reading)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
                isSaving = false
            }
        }
    }
}

#Preview {
    AddVitalReadingView()
}
