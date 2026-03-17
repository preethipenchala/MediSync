//
//  MedicalRecordsView.swift
//  MediSync - Features/MedicalRecords
//
//  Documents, lab results, imaging, uploaded documents.
//

import SwiftUI
import Combine

// MARK: - Medical Record Model

struct MedicalRecord: Identifiable, Codable, Sendable {
    let id: UUID
    var title: String
    var category: RecordCategory
    var provider: String
    var date: Date
    var notes: String?
    var fileURL: URL?
    var fileSize: Int64?
    
    init(
        id: UUID = UUID(),
        title: String,
        category: RecordCategory,
        provider: String,
        date: Date = Date(),
        notes: String? = nil,
        fileURL: URL? = nil,
        fileSize: Int64? = nil
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.provider = provider
        self.date = date
        self.notes = notes
        self.fileURL = fileURL
        self.fileSize = fileSize
    }
}

enum RecordCategory: String, Codable, CaseIterable, Sendable {
    case labResult = "Lab Results"
    case imaging = "Imaging"
    case doctorNotes = "Doctor Notes"
    case prescription = "Prescriptions"
    case vaccination = "Vaccinations"
    case uploadedDocument = "Uploaded Documents"
    
    var icon: String {
        switch self {
        case .labResult: return "flask.fill"
        case .imaging: return "photo.on.rectangle.angled"
        case .doctorNotes: return "doc.text.fill"
        case .prescription: return "pills.fill"
        case .vaccination: return "syringe.fill"
        case .uploadedDocument: return "folder.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .labResult: return .blue
        case .imaging: return .purple
        case .doctorNotes: return .green
        case .prescription: return .orange
        case .vaccination: return .teal
        case .uploadedDocument: return .gray
        }
    }
}

// MARK: - Medical Records View

struct MedicalRecordsView: View {
    @StateObject private var viewModel = MedicalRecordsViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: RecordCategory?
    @State private var showUploadSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryChip(
                                title: "All",
                                icon: "tray.full.fill",
                                isSelected: selectedCategory == nil,
                                color: DSColors.primary
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(RecordCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    title: category.rawValue,
                                    icon: category.icon,
                                    isSelected: selectedCategory == category,
                                    color: category.color
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Records
                    if filteredRecords.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 56))
                                .foregroundColor(DSColors.textSecondary.opacity(0.5))
                            
                            Text("No Records Found")
                                .font(DSFonts.titleMedium)
                                .foregroundColor(DSColors.text)
                            
                            Text("Upload medical documents or they'll appear here after appointments.")
                                .font(DSFonts.bodyMedium)
                                .foregroundColor(DSColors.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                        .padding(.top, 60)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredRecords) { record in
                                MedicalRecordRow(record: record)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Medical Records")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showUploadSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(DSColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showUploadSheet) {
                UploadRecordView(viewModel: viewModel)
            }
        }
    }
    
    private var filteredRecords: [MedicalRecord] {
        if let category = selectedCategory {
            return viewModel.records.filter { $0.category == category }
        }
        return viewModel.records
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(DSFonts.labelMedium)
            }
            .foregroundColor(isSelected ? .white : color)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? color : color.opacity(0.1))
            .cornerRadius(20)
        }
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Medical Record Row

struct MedicalRecordRow: View {
    let record: MedicalRecord
    @State private var showDetail = false
    
    var body: some View {
        Button {
            showDetail = true
        } label: {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(record.category.color.opacity(0.15))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: record.category.icon)
                            .foregroundColor(record.category.color)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(record.title)
                        .font(DSFonts.bodyLarge)
                        .fontWeight(.medium)
                        .foregroundColor(DSColors.text)
                    
                    Text(record.provider)
                        .font(DSFonts.bodySmall)
                        .foregroundColor(DSColors.textSecondary)
                    
                    Text(record.date, style: .date)
                        .font(DSFonts.caption)
                        .foregroundColor(DSColors.textTertiary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(DSColors.textTertiary)
                    .font(.caption)
            }
            .padding()
            .background(DSColors.surfaceElevated)
            .cornerRadius(12)
        }
        .sheet(isPresented: $showDetail) {
            RecordDetailView(record: record)
        }
    }
}

// MARK: - Record Detail View

struct RecordDetailView: View {
    let record: MedicalRecord
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(record.category.color.opacity(0.15))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Image(systemName: record.category.icon)
                                    .font(.system(size: 32))
                                    .foregroundColor(record.category.color)
                            )
                        
                        Text(record.title)
                            .font(DSFonts.headlineSmall)
                            .foregroundColor(DSColors.text)
                        
                        Text(record.category.rawValue)
                            .font(DSFonts.labelMedium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(record.category.color)
                            .cornerRadius(12)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Details
                    DSCard {
                        VStack(alignment: .leading, spacing: 12) {
                            DetailRow(label: "Provider", value: record.provider)
                            Divider()
                            DetailRow(label: "Date", value: record.date.formatted(date: .long, time: .omitted))
                            if let notes = record.notes {
                                Divider()
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Notes")
                                        .font(DSFonts.bodyMedium)
                                        .foregroundColor(DSColors.textSecondary)
                                    Text(notes)
                                        .font(DSFonts.bodyMedium)
                                        .foregroundColor(DSColors.text)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Actions
                    VStack(spacing: 12) {
                        DSButton(title: "Share Record", icon: "square.and.arrow.up", style: .outline) {}
                        DSButton(title: "Download PDF", icon: "arrow.down.doc", style: .outline) {}
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Record Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct DetailRow: View {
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
        }
    }
}

// MARK: - Upload Record View

struct UploadRecordView: View {
    @ObservedObject var viewModel: MedicalRecordsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var selectedCategory: RecordCategory = .uploadedDocument
    @State private var provider = ""
    @State private var notes = ""
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Record Information") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(RecordCategory.allCases, id: \.self) { category in
                            Label(category.rawValue, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    
                    TextField("Provider / Doctor", text: $provider)
                    
                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                }
                
                Section("Notes (Optional)") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
                
                Section("Attachment") {
                    Button {
                        // Document picker would be presented here
                    } label: {
                        Label("Choose File", systemImage: "doc.badge.plus")
                    }
                    
                    Button {
                        // Camera would be presented here
                    } label: {
                        Label("Scan Document", systemImage: "camera.fill")
                    }
                }
            }
            .navigationTitle("Add Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let record = MedicalRecord(
                            title: title,
                            category: selectedCategory,
                            provider: provider,
                            date: selectedDate,
                            notes: notes.isEmpty ? nil : notes
                        )
                        viewModel.addRecord(record)
                        dismiss()
                    }
                    .disabled(title.isEmpty || provider.isEmpty)
                }
            }
        }
    }
}

// MARK: - View Model

@MainActor
final class MedicalRecordsViewModel: ObservableObject {
    @Published var records: [MedicalRecord] = MedicalRecord.mockRecords
    @Published var isLoading = false
    
    func addRecord(_ record: MedicalRecord) {
        records.insert(record, at: 0)
    }
    
    func deleteRecord(at indexSet: IndexSet) {
        records.remove(atOffsets: indexSet)
    }
}

// MARK: - Mock Data

extension MedicalRecord {
    static let mockRecords: [MedicalRecord] = [
        MedicalRecord(
            title: "Complete Blood Count (CBC)",
            category: .labResult,
            provider: "Dr. Sarah Johnson",
            date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            notes: "All values within normal range"
        ),
        MedicalRecord(
            title: "Chest X-Ray",
            category: .imaging,
            provider: "MediSync Radiology",
            date: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            notes: "No abnormalities detected"
        ),
        MedicalRecord(
            title: "Annual Physical Exam",
            category: .doctorNotes,
            provider: "Dr. Michael Chen",
            date: Calendar.current.date(byAdding: .month, value: -1, to: Date())!,
            notes: "Patient in good health. Continue current medications."
        ),
        MedicalRecord(
            title: "COVID-19 Vaccine (Booster)",
            category: .vaccination,
            provider: "City Health Clinic",
            date: Calendar.current.date(byAdding: .month, value: -3, to: Date())!
        ),
        MedicalRecord(
            title: "Lipid Panel",
            category: .labResult,
            provider: "Dr. Sarah Johnson",
            date: Calendar.current.date(byAdding: .month, value: -2, to: Date())!,
            notes: "LDL slightly elevated. Recommended dietary changes."
        ),
        MedicalRecord(
            title: "Blood Pressure Log",
            category: .uploadedDocument,
            provider: "Self-recorded",
            date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!
        )
    ]
}

// MARK: - Preview

#Preview {
    MedicalRecordsView()
}
