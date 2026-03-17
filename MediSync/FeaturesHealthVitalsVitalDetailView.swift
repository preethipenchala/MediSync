//
//  VitalDetailView.swift
//  MediSync - Features/HealthVitals
//
//  Detailed vital chart with statistics and time range selection.
//

import SwiftUI
import Combine
import Charts

// MARK: - Vital Detail View

struct VitalDetailView: View {
    let vitalType: VitalType
    @StateObject private var viewModel: VitalDetailViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(vitalType: VitalType) {
        self.vitalType = vitalType
        _viewModel = StateObject(wrappedValue: VitalDetailViewModel(type: vitalType))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Current value header
                    VStack(spacing: 8) {
                        Image(systemName: vitalType.icon)
                            .font(.system(size: 36))
                            .foregroundColor(Color.vitalColor(for: vitalType))
                        
                        if let latest = viewModel.readings.last {
                            Text(String(format: vitalType == .steps ? "%.0f" : "%.1f", latest.value))
                                .font(DSFonts.displaySmall)
                                .foregroundColor(DSColors.text)
                            
                            Text(vitalType.unit)
                                .font(DSFonts.bodyMedium)
                                .foregroundColor(DSColors.textSecondary)
                            
                            HStack(spacing: 4) {
                                Image(systemName: latest.status.icon)
                                Text(latest.status.rawValue)
                            }
                            .font(DSFonts.labelMedium)
                            .foregroundColor(latest.status.uiColor)
                        } else {
                            Text("--")
                                .font(DSFonts.displaySmall)
                                .foregroundColor(DSColors.textSecondary)
                        }
                    }
                    .padding(.top, 8)
                    
                    // Time range picker
                    Picker("Time Range", selection: $viewModel.selectedRange) {
                        Text("1D").tag(TimeRange.day)
                        Text("1W").tag(TimeRange.week)
                        Text("1M").tag(TimeRange.month)
                        Text("3M").tag(TimeRange.threeMonths)
                        Text("1Y").tag(TimeRange.year)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: viewModel.selectedRange) { _, _ in
                        Task { await viewModel.loadReadings() }
                    }
                    
                    // Chart
                    if !viewModel.readings.isEmpty {
                        VitalChart(
                            readings: viewModel.readings,
                            vitalType: vitalType,
                            selectedReading: $viewModel.selectedReading
                        )
                        .frame(height: 250)
                        .padding(.horizontal)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 40))
                                .foregroundColor(DSColors.textSecondary.opacity(0.5))
                            Text("No data available for this period")
                                .font(DSFonts.bodyMedium)
                                .foregroundColor(DSColors.textSecondary)
                        }
                        .frame(height: 250)
                    }
                    
                    // Statistics
                    if !viewModel.readings.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Statistics")
                                .font(DSFonts.titleMedium)
                                .foregroundColor(DSColors.text)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                StatCard(
                                    title: "Average",
                                    value: String(format: "%.1f", viewModel.averageValue),
                                    unit: vitalType.unit,
                                    color: .blue
                                )
                                StatCard(
                                    title: "Min",
                                    value: String(format: "%.1f", viewModel.minValue),
                                    unit: vitalType.unit,
                                    color: .green
                                )
                                StatCard(
                                    title: "Max",
                                    value: String(format: "%.1f", viewModel.maxValue),
                                    unit: vitalType.unit,
                                    color: .red
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Recent readings
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Readings")
                            .font(DSFonts.titleMedium)
                            .foregroundColor(DSColors.text)
                        
                        ForEach(viewModel.readings.suffix(5).reversed()) { reading in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(String(format: "%.1f", reading.value) + " " + reading.unit)
                                        .font(DSFonts.bodyLarge)
                                        .fontWeight(.medium)
                                        .foregroundColor(DSColors.text)
                                    Text(reading.timestamp.formatted(date: .abbreviated, time: .shortened))
                                        .font(DSFonts.caption)
                                        .foregroundColor(DSColors.textSecondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: reading.source.icon)
                                    .foregroundColor(DSColors.textSecondary)
                                    .font(.caption)
                                
                                Circle()
                                    .fill(reading.status.uiColor)
                                    .frame(width: 8, height: 8)
                            }
                            .padding(12)
                            .background(DSColors.surfaceElevated)
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)
            }
            .navigationTitle(vitalType.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                await viewModel.loadReadings()
            }
        }
    }
}

// MARK: - Vital Chart

struct VitalChart: View {
    let readings: [VitalReading]
    let vitalType: VitalType
    @Binding var selectedReading: VitalReading?
    
    var body: some View {
        Chart {
            ForEach(readings) { reading in
                LineMark(
                    x: .value("Time", reading.timestamp),
                    y: .value("Value", reading.value)
                )
                .foregroundStyle(Color.vitalColor(for: vitalType).gradient)
                .interpolationMethod(.catmullRom)
                
                AreaMark(
                    x: .value("Time", reading.timestamp),
                    y: .value("Value", reading.value)
                )
                .foregroundStyle(
                    Color.vitalColor(for: vitalType).opacity(0.1).gradient
                )
                .interpolationMethod(.catmullRom)
                
                if let selected = selectedReading, selected.id == reading.id {
                    PointMark(
                        x: .value("Time", reading.timestamp),
                        y: .value("Value", reading.value)
                    )
                    .foregroundStyle(Color.vitalColor(for: vitalType))
                    .symbolSize(100)
                    .annotation(position: .top) {
                        VStack(spacing: 2) {
                            Text(String(format: "%.1f", reading.value))
                                .font(DSFonts.labelLarge)
                                .fontWeight(.bold)
                            Text(reading.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(size: 9))
                        }
                        .foregroundColor(DSColors.text)
                        .padding(6)
                        .background(DSColors.surfaceElevated)
                        .cornerRadius(6)
                        .shadow(radius: 2)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .chartOverlay { proxy in
            GeometryReader { geo in
                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .gesture(
                        SpatialTapGesture()
                            .onEnded { value in
                                guard let plotFrame = proxy.plotFrame else { return }
                                let origin = geo[plotFrame].origin
                                let location = CGPoint(
                                    x: value.location.x - origin.x,
                                    y: value.location.y - origin.y
                                )
                                if let date: Date = proxy.value(atX: location.x) {
                                    selectedReading = readings.min(by: {
                                        abs($0.timestamp.timeIntervalSince(date)) <
                                        abs($1.timestamp.timeIntervalSince(date))
                                    })
                                }
                            }
                    )
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(DSFonts.caption)
                .foregroundColor(DSColors.textSecondary)
            Text(value)
                .font(DSFonts.titleMedium)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(unit)
                .font(DSFonts.caption)
                .foregroundColor(DSColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(DSColors.surfaceElevated)
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value) \(unit)")
    }
}

// MARK: - Time Range

enum TimeRange: String, CaseIterable {
    case day = "1D"
    case week = "1W"
    case month = "1M"
    case threeMonths = "3M"
    case year = "1Y"
    
    var days: Int {
        switch self {
        case .day: return 1
        case .week: return 7
        case .month: return 30
        case .threeMonths: return 90
        case .year: return 365
        }
    }
}

// MARK: - View Model

@MainActor
final class VitalDetailViewModel: ObservableObject {
    @Published var readings: [VitalReading] = []
    @Published var selectedRange: TimeRange = .week
    @Published var selectedReading: VitalReading?
    @Published var isLoading = false
    
    private let type: VitalType
    private let repository: VitalRepository
    
    init(type: VitalType, repository: VitalRepository? = nil) {
        self.type = type
        self.repository = repository ?? DependencyContainer.shared.vitalRepository
    }
    
    var averageValue: Double {
        guard !readings.isEmpty else { return 0 }
        return readings.map(\.value).reduce(0, +) / Double(readings.count)
    }
    
    var minValue: Double {
        readings.map(\.value).min() ?? 0
    }
    
    var maxValue: Double {
        readings.map(\.value).max() ?? 0
    }
    
    func loadReadings() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            readings = try await repository.fetchVitalReadings(type: type, days: selectedRange.days)
        } catch {
            readings = VitalReading.mockReadings(for: type, days: selectedRange.days)
        }
    }
}

// MARK: - Preview

#Preview {
    VitalDetailView(vitalType: .heartRate)
}
