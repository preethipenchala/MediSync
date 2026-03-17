//
//  HealthVitalsView.swift
//  MedSync Pro - Features/HealthVitals
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI
import Combine

// MARK: - Health Vitals View

struct HealthVitalsView: View {
    @StateObject private var viewModel = HealthVitalsViewModel()
    @State private var showAddReading = false
    @State private var selectedVitalType: VitalType?
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Summary cards
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(VitalType.allCases, id: \.self) { type in
                            Button {
                                selectedVitalType = type
                            } label: {
                                VitalCard(type: type)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Health Vitals")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        Task {
                            await viewModel.requestHealthKitAuthorization()
                        }
                    } label: {
                        Image(systemName: "heart.text.square.fill")
                            .foregroundColor(DSColors.primary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddReading = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(DSColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showAddReading) {
                AddVitalReadingView()
            }
            .sheet(item: $selectedVitalType) { type in
                VitalDetailView(vitalType: type)
            }
            .task {
                await viewModel.loadVitals()
            }
        }
    }
}

// Make VitalType conform to Identifiable for sheet(item:)
extension VitalType: Identifiable {
    public var id: String { rawValue }
}

// MARK: - Vital Card

struct VitalCard: View {
    let type: VitalType
    @State private var reading: VitalReading?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: type.icon)
                    .foregroundColor(Color.vitalColor(for: type))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundColor(DSColors.textTertiary)
            }
            
            if let reading = reading {
                Text(String(format: "%.0f", reading.value))
                    .font(DSFonts.vitalValue)
                    .foregroundColor(DSColors.text)
                
                Text(type.unit)
                    .font(DSFonts.labelMedium)
                    .foregroundColor(DSColors.textSecondary)
            } else {
                Text("--")
                    .font(DSFonts.vitalValue)
                    .foregroundColor(DSColors.textSecondary)
            }
            
            Text(type.rawValue)
                .font(DSFonts.caption)
                .foregroundColor(DSColors.textSecondary)
                .lineLimit(2)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColors.surfaceElevated)
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(type.rawValue): \(reading.map { String(format: "%.0f", $0.value) + " " + type.unit } ?? "No data")")
        .task {
            reading = VitalReading.mockReadings(for: type, days: 1).first
        }
    }
}

// MARK: - View Model

@MainActor
final class HealthVitalsViewModel: ObservableObject {
    @Published var vitals: [VitalType: [VitalReading]] = [:]
    @Published var isLoading = false
    
    private let repository: VitalRepository
    
    init(repository: VitalRepository? = nil) {
        self.repository = repository ?? DependencyContainer.shared.vitalRepository
    }
    
    func loadVitals() async {
        isLoading = true
        defer { isLoading = false }
        
        for type in VitalType.allCases {
            do {
                let readings = try await repository.fetchVitalReadings(type: type, days: 7)
                vitals[type] = readings
            } catch {
                print("Failed to load \(type.rawValue): \(error)")
            }
        }
    }
    
    func requestHealthKitAuthorization() async {
        do {
            try await repository.requestHealthKitAuthorization()
            await loadVitals()
        } catch {
            print("HealthKit authorization failed: \(error)")
        }
    }
}

// MARK: - Preview

#Preview {
    HealthVitalsView()
}
