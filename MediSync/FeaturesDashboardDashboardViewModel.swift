//
//  DashboardViewModel.swift
//  MedSync Pro - Features/Dashboard
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import Combine

// MARK: - Dashboard ViewModel

@MainActor
final class DashboardViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var nextAppointment: DomainAppointment?
    @Published var vitalsSummary: [VitalSummary] = []
    @Published var healthTip: String = "Stay hydrated! Drink at least 8 glasses of water daily."
    @Published var isLoading = false
    
    // Combine subjects to support reactive streams / Combine subscribers
    let nextAppointmentSubject = PassthroughSubject<DomainAppointment?, Never>()
    let vitalsSummarySubject = PassthroughSubject<[VitalSummary], Never>()

    // MARK: - Dependencies
    
    private let appointmentRepository: AppointmentRepository
    private let vitalRepository: VitalRepository
    
    // MARK: - Initialization
    
    init(
        appointmentRepository: AppointmentRepository? = nil,
        vitalRepository: VitalRepository? = nil
    ) {
        self.appointmentRepository = appointmentRepository ?? DependencyContainer.shared.appointmentRepository
        self.vitalRepository = vitalRepository ?? DependencyContainer.shared.vitalRepository
    }
    
    // MARK: - Public Methods
    
    func loadData() async {
        isLoading = true
        defer { isLoading = false }
        
        await loadNextAppointment()
        await loadVitalsSummary()
        loadHealthTip()
    }
    
    func refresh() async {
        await loadData()
    }
    
    // MARK: - Private Methods
    
    private func loadNextAppointment() async {
        do {
            let appointments = try await appointmentRepository.fetchAppointments()
            
            // Find the next upcoming appointment
            let next = appointments
                .filter { $0.isUpcoming }
                .sorted { $0.scheduledAt < $1.scheduledAt }
                .first
            
            nextAppointment = next
            nextAppointmentSubject.send(next)
        } catch {
            print("❌ Failed to load appointments: \(error)")
            nextAppointment = nil
            nextAppointmentSubject.send(nil)
        }
    }
    
    private func loadVitalsSummary() async {
        do {
            // Load vitals for the most important types
            let types: [DomainVitalType] = [.heartRate, .bloodOxygen, .steps, .sleepHours]
            
            var summaries: [VitalSummary] = []
            
            for type in types {
                let readings = try await vitalRepository.fetchVitalReadings(type: type, days: 7)
                
                if !readings.isEmpty {
                    let currentValue = readings.last?.value ?? 0
                    let previousValue = readings.count > 1 ? readings[readings.count - 2].value : nil
                    let average = readings.map { $0.value }.reduce(0, +) / Double(readings.count)
                    let min = readings.map { $0.value }.min() ?? 0
                    let max = readings.map { $0.value }.max() ?? 0
                    
                    let trend: VitalTrend
                    if let previous = previousValue {
                        if currentValue > previous * 1.05 {
                            trend = .up
                        } else if currentValue < previous * 0.95 {
                            trend = .down
                        } else {
                            trend = .stable
                        }
                    } else {
                        trend = .stable
                    }
                    
                    let summary = VitalSummary(
                        type: type,
                        currentValue: currentValue,
                        previousValue: previousValue,
                        readings: readings,
                        averageValue: average,
                        minValue: min,
                        maxValue: max,
                        trend: trend
                    )
                    
                    summaries.append(summary)
                }
            }
            
            vitalsSummary = summaries
            vitalsSummarySubject.send(summaries)
        } catch {
            print("❌ Failed to load vitals: \(error)")
            // Use mock data as fallback
            vitalsSummary = VitalSummary.mockSummaries
            vitalsSummarySubject.send(vitalsSummary)
        }
    }
    
    private func loadHealthTip() {
        let tips = [
            "Stay hydrated! Drink at least 8 glasses of water daily.",
            "Aim for 7-9 hours of quality sleep each night.",
            "Regular exercise can reduce the risk of chronic diseases by up to 50%.",
            "Eating a balanced diet rich in fruits and vegetables supports your immune system.",
            "Take breaks from screens every 20 minutes to protect your eye health.",
            "Walking 10,000 steps daily can significantly improve cardiovascular health.",
            "Meditation for just 10 minutes a day can reduce stress and anxiety.",
            "Regular health check-ups can catch potential issues early."
        ]
        
        healthTip = tips.randomElement() ?? tips[0]
    }
}
