//
//  PrescriptionListView.swift
//  MedSync Pro - Features/Prescriptions
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI
import Combine

// MARK: - Prescription List View

struct PrescriptionListView: View {
    @StateObject private var viewModel = PrescriptionListViewModel()
    
    var body: some View {
        NavigationStack {
            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.prescriptions.isEmpty {
                EmptyStateView(
                    icon: "pills",
                    title: "No Prescriptions",
                    message: "You don't have any prescriptions yet"
                )
            } else {
                List {
                    ForEach(viewModel.prescriptions) { prescription in
                        PrescriptionRow(prescription: prescription)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .refreshable {
                    await viewModel.loadPrescriptions()
                }
            }
        }
        .navigationTitle("Prescriptions")
        .task {
            await viewModel.loadPrescriptions()
        }
    }
}

// MARK: - Prescription Row

struct PrescriptionRow: View {
    let prescription: Prescription
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(prescription.doctorName)
                        .font(DSFonts.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(DSColors.text)
                    
                    Text(prescription.diagnosis)
                        .font(DSFonts.bodyMedium)
                        .foregroundColor(DSColors.textSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(prescription.medicationCount)")
                        .font(DSFonts.titleLarge)
                        .fontWeight(.bold)
                        .foregroundColor(DSColors.primary)
                    Text("medications")
                        .font(DSFonts.caption)
                        .foregroundColor(DSColors.textSecondary)
                }
            }
            
            Divider()
            
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                    Text(prescription.issuedAt, style: .date)
                }
                .font(DSFonts.bodySmall)
                .foregroundColor(DSColors.textSecondary)
                
                Spacer()
                
                if prescription.refillsRemaining > 0 {
                    Text("\(prescription.refillsRemaining) refills left")
                        .font(DSFonts.bodySmall)
                        .foregroundColor(DSColors.success)
                }
            }
        }
        .padding()
        .background(DSColors.surfaceElevated)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - View Model

@MainActor
final class PrescriptionListViewModel: ObservableObject {
    @Published var prescriptions: [Prescription] = []
    @Published var isLoading = false
    
    private let repository: PrescriptionRepository
    
    init(repository: PrescriptionRepository? = nil) {
        self.repository = repository ?? DependencyContainer.shared.prescriptionRepository
    }
    
    func loadPrescriptions() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            prescriptions = try await repository.fetchPrescriptions()
        } catch {
            print("❌ Failed to load prescriptions: \(error)")
        }
    }
}

// MARK: - Preview

#Preview {
    PrescriptionListView()
}
