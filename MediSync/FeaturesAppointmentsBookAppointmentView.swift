//
//  BookAppointmentView.swift
//  MediSync - Features/Appointments
//
//  Multi-step appointment booking flow.
//

import SwiftUI
import Combine

// MARK: - Book Appointment View

struct BookAppointmentView: View {
    @StateObject private var viewModel = BookAppointmentViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Step indicator
                StepIndicator(currentStep: viewModel.currentStep, totalSteps: 4)
                    .padding()
                
                // Step content
                Group {
                    switch viewModel.currentStep {
                    case 1:
                        SpecialtySelectionStep(viewModel: viewModel)
                    case 2:
                        DoctorSelectionStep(viewModel: viewModel)
                    case 3:
                        DateTimeSelectionStep(viewModel: viewModel)
                    case 4:
                        ConfirmationStep(viewModel: viewModel)
                    default:
                        EmptyView()
                    }
                }
                .frame(maxHeight: .infinity)
                
                // Navigation buttons
                HStack(spacing: 16) {
                    if viewModel.currentStep > 1 {
                        DSButton(title: "Back", style: .outline, isFullWidth: false) {
                            withAnimation { viewModel.previousStep() }
                        }
                    }
                    
                    if viewModel.currentStep < 4 {
                        DSButton(title: "Next", isFullWidth: true, isDisabled: !viewModel.canProceed) {
                            withAnimation { viewModel.nextStep() }
                        }
                    } else {
                        DSButton(title: "Confirm Booking", icon: "checkmark.circle", isLoading: viewModel.isBooking) {
                            Task {
                                await viewModel.bookAppointment()
                                if viewModel.bookingSuccessful {
                                    dismiss()
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Book Appointment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Booking Error", isPresented: $viewModel.showError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
}

// MARK: - Step Indicator

struct StepIndicator: View {
    let currentStep: Int
    let totalSteps: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...totalSteps, id: \.self) { step in
                Circle()
                    .fill(step <= currentStep ? DSColors.primary : DSColors.border)
                    .frame(width: 10, height: 10)
                
                if step < totalSteps {
                    Rectangle()
                        .fill(step < currentStep ? DSColors.primary : DSColors.border)
                        .frame(height: 2)
                }
            }
        }
        .accessibilityLabel("Step \(currentStep) of \(totalSteps)")
    }
}

// MARK: - Step 1: Specialty Selection

struct SpecialtySelectionStep: View {
    @ObservedObject var viewModel: BookAppointmentViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Select Specialty")
                    .font(DSFonts.headlineSmall)
                    .foregroundColor(DSColors.text)
                
                Text("Choose the type of doctor you'd like to see")
                    .font(DSFonts.bodyMedium)
                    .foregroundColor(DSColors.textSecondary)
                
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(MedicalSpecialization.allCases, id: \.self) { spec in
                        Button {
                            viewModel.selectedSpecialty = spec
                        } label: {
                            VStack(spacing: 12) {
                                Image(systemName: spec.icon)
                                    .font(.system(size: 28))
                                    .foregroundColor(viewModel.selectedSpecialty == spec ? .white : DSColors.primary)
                                
                                Text(spec.rawValue)
                                    .font(DSFonts.bodyMedium)
                                    .foregroundColor(viewModel.selectedSpecialty == spec ? .white : DSColors.text)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.selectedSpecialty == spec ? DSColors.primary : DSColors.surfaceElevated)
                            .cornerRadius(12)
                        }
                        .accessibilityLabel(spec.rawValue)
                        .accessibilityAddTraits(viewModel.selectedSpecialty == spec ? .isSelected : [])
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Step 2: Doctor Selection

struct DoctorSelectionStep: View {
    @ObservedObject var viewModel: BookAppointmentViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Choose Doctor")
                    .font(DSFonts.headlineSmall)
                    .foregroundColor(DSColors.text)
                
                if viewModel.isLoadingDoctors {
                    DSLoadingView(message: "Finding doctors...")
                } else {
                    ForEach(viewModel.availableDoctors) { doctor in
                        DoctorSelectionCard(
                            doctor: doctor,
                            isSelected: viewModel.selectedDoctor?.id == doctor.id,
                            onSelect: { viewModel.selectedDoctor = doctor }
                        )
                    }
                }
            }
            .padding()
        }
        .task {
            await viewModel.loadDoctors()
        }
    }
}

// MARK: - Doctor Selection Card

struct DoctorSelectionCard: View {
    let doctor: Doctor
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                Circle()
                    .fill(LinearGradient(
                        colors: [DSColors.primary, DSColors.secondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 56, height: 56)
                    .overlay(
                        Text(doctor.fullName.prefix(1))
                            .font(DSFonts.titleLarge)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(doctor.fullName)
                        .font(DSFonts.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(DSColors.text)
                    
                    Text(doctor.specialization)
                        .font(DSFonts.bodySmall)
                        .foregroundColor(DSColors.textSecondary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text(String(format: "%.1f", doctor.rating))
                            .font(DSFonts.labelMedium)
                        Text("(\(doctor.reviewCount) reviews)")
                            .font(DSFonts.caption)
                            .foregroundColor(DSColors.textSecondary)
                    }
                    
                    Text("$\(Int(doctor.consultationFee))")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.primary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(DSColors.primary)
                        .font(.title3)
                }
            }
            .padding()
            .background(isSelected ? DSColors.primary.opacity(0.08) : DSColors.surfaceElevated)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? DSColors.primary : Color.clear, lineWidth: 2)
            )
        }
        .accessibilityLabel("\(doctor.fullName), \(doctor.specialization), rating \(String(format: "%.1f", doctor.rating))")
    }
}

// MARK: - Step 3: Date/Time Selection

struct DateTimeSelectionStep: View {
    @ObservedObject var viewModel: BookAppointmentViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Select Date & Time")
                    .font(DSFonts.headlineSmall)
                    .foregroundColor(DSColors.text)
                
                // Appointment type
                VStack(alignment: .leading, spacing: 8) {
                    Text("Appointment Type")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    Picker("Type", selection: $viewModel.selectedType) {
                        ForEach(AppointmentType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Date picker
                DatePicker(
                    "Appointment Date",
                    selection: $viewModel.selectedDate,
                    in: Date()...,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .datePickerStyle(.graphical)
                .tint(DSColors.primary)
                
                // Notes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes (optional)")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 80)
                        .padding(8)
                        .background(DSColors.backgroundSecondary)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(DSColors.border, lineWidth: 1)
                        )
                }
            }
            .padding()
        }
    }
}

// MARK: - Step 4: Confirmation

struct ConfirmationStep: View {
    @ObservedObject var viewModel: BookAppointmentViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 56))
                    .foregroundColor(DSColors.primary)
                
                Text("Confirm Your Appointment")
                    .font(DSFonts.headlineSmall)
                    .foregroundColor(DSColors.text)
                
                DSCard {
                    VStack(alignment: .leading, spacing: 12) {
                        ConfirmationRow(label: "Doctor", value: viewModel.selectedDoctor?.fullName ?? "--")
                        Divider()
                        ConfirmationRow(label: "Specialty", value: viewModel.selectedSpecialty?.rawValue ?? "--")
                        Divider()
                        ConfirmationRow(label: "Type", value: viewModel.selectedType.rawValue)
                        Divider()
                        ConfirmationRow(label: "Date", value: viewModel.selectedDate.formatted(date: .long, time: .shortened))
                        Divider()
                        ConfirmationRow(label: "Fee", value: "$\(Int(viewModel.selectedDoctor?.consultationFee ?? 0))")
                        
                        if !viewModel.notes.isEmpty {
                            Divider()
                            ConfirmationRow(label: "Notes", value: viewModel.notes)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.top, 24)
        }
    }
}

struct ConfirmationRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(DSFonts.bodyMedium)
                .foregroundColor(DSColors.textSecondary)
            Spacer()
            Text(value)
                .font(DSFonts.bodyMedium)
                .fontWeight(.medium)
                .foregroundColor(DSColors.text)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - View Model

@MainActor
final class BookAppointmentViewModel: ObservableObject {
    @Published var currentStep = 1
    @Published var selectedSpecialty: MedicalSpecialization?
    @Published var selectedDoctor: Doctor?
    @Published var selectedDate = Date().addingTimeInterval(86400)
    @Published var selectedType: AppointmentType = .video
    @Published var notes = ""
    @Published var availableDoctors: [Doctor] = []
    @Published var isLoadingDoctors = false
    @Published var isBooking = false
    @Published var bookingSuccessful = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let repository: AppointmentRepository
    
    init(repository: AppointmentRepository? = nil) {
        self.repository = repository ?? DependencyContainer.shared.appointmentRepository
    }
    
    var canProceed: Bool {
        switch currentStep {
        case 1: return selectedSpecialty != nil
        case 2: return selectedDoctor != nil
        case 3: return true
        default: return true
        }
    }
    
    func nextStep() {
        guard canProceed, currentStep < 4 else { return }
        currentStep += 1
    }
    
    func previousStep() {
        guard currentStep > 1 else { return }
        currentStep -= 1
    }
    
    func loadDoctors() async {
        guard let specialty = selectedSpecialty else { return }
        isLoadingDoctors = true
        defer { isLoadingDoctors = false }
        
        do {
            availableDoctors = try await repository.fetchDoctors(specialization: specialty.rawValue)
        } catch {
            availableDoctors = Doctor.mockDoctors.filter {
                $0.specialization == specialty.rawValue
            }
            if availableDoctors.isEmpty {
                availableDoctors = Doctor.mockDoctors
            }
        }
    }
    
    func bookAppointment() async {
        guard let doctor = selectedDoctor else { return }
        isBooking = true
        defer { isBooking = false }
        
        let appointment = Appointment(
            patientId: UUID(),
            doctorId: doctor.id,
            doctorName: doctor.fullName,
            specialization: doctor.specialization,
            scheduledAt: selectedDate,
            type: selectedType,
            status: .upcoming,
            notes: notes.isEmpty ? nil : notes
        )
        
        do {
            _ = try await repository.bookAppointment(appointment)
            bookingSuccessful = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

// MARK: - Preview

#Preview {
    BookAppointmentView()
}
