//
//  HealthKitManager.swift
//  MedSync Pro - HealthKit Integration
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import HealthKit
import Combine

// MARK: - HealthKit Manager

@MainActor
final class HealthKitManager: ObservableObject {
    // MARK: - Singleton
    
    static let shared = HealthKitManager()
    
    // MARK: - Published Properties
    
    @Published var isAuthorized: Bool = false
    @Published var authorizationStatus: [HKObjectType: HKAuthorizationStatus] = [:]
    
    // MARK: - Private Properties
    
    private let healthStore = HKHealthStore()
    
    // MARK: - Initialization
    
    private init() {
        checkAvailability()
    }
    
    // MARK: - Availability
    
    func checkAvailability() -> Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    // MARK: - Authorization
    
    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }
        
        let typesToRead = Set([
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!,
            HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
            HKObjectType.quantityType(forIdentifier: .oxygenSaturation)!,
            HKObjectType.quantityType(forIdentifier: .bodyTemperature)!,
            HKObjectType.quantityType(forIdentifier: .bodyMass)!,
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .bloodGlucose)!,
            HKObjectType.quantityType(forIdentifier: .respiratoryRate)!,
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        ])
        
        let typesToWrite = Set([
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!,
            HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
            HKObjectType.quantityType(forIdentifier: .bodyMass)!,
            HKObjectType.quantityType(forIdentifier: .bloodGlucose)!
        ])
        
        try await healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead)
        isAuthorized = true
    }
    
    // MARK: - Query Vital Readings
    
    func fetchVitalReadings(type: VitalType, startDate: Date, endDate: Date = Date()) async throws -> [VitalReading] {
        guard let hkType = type.healthKitQuantityType else {
            throw HealthKitError.unsupportedType
        }
        
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: hkType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let readings = (samples as? [HKQuantitySample])?.compactMap { sample in
                    self.convertToVitalReading(sample: sample, type: type)
                } ?? []
                
                continuation.resume(returning: readings)
            }
            
            healthStore.execute(query)
        }
    }
    
    // MARK: - Query Statistics
    
    func fetchStatistics(type: VitalType, days: Int = 7) async throws -> HKStatistics? {
        guard let hkType = type.healthKitQuantityType else {
            throw HealthKitError.unsupportedType
        }
        
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        let endDate = Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        let options: HKStatisticsOptions = type.statisticsOptions
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: hkType,
                quantitySamplePredicate: predicate,
                options: options
            ) { _, statistics, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                continuation.resume(returning: statistics)
            }
            
            healthStore.execute(query)
        }
    }
    
    // MARK: - Save Vital Reading
    
    func saveVitalReading(_ reading: VitalReading) async throws {
        guard let hkType = reading.type.healthKitQuantityType else {
            throw HealthKitError.unsupportedType
        }
        
        let unit = reading.type.healthKitUnit
        let quantity = HKQuantity(unit: unit, doubleValue: reading.value)
        
        let sample = HKQuantitySample(
            type: hkType,
            quantity: quantity,
            start: reading.timestamp,
            end: reading.timestamp
        )
        
        try await healthStore.save(sample)
    }
    
    // MARK: - Background Delivery
    
    func enableBackgroundDelivery(for type: VitalType, frequency: HKUpdateFrequency = .hourly) async throws {
        guard let hkType = type.healthKitQuantityType else {
            throw HealthKitError.unsupportedType
        }
        
        try await healthStore.enableBackgroundDelivery(for: hkType, frequency: frequency)
    }
    
    func disableBackgroundDelivery(for type: VitalType) async throws {
        guard let hkType = type.healthKitQuantityType else {
            throw HealthKitError.unsupportedType
        }
        
        try await healthStore.disableBackgroundDelivery(for: hkType)
    }
    
    // MARK: - Private Helper Methods
    
    private func convertToVitalReading(sample: HKQuantitySample, type: VitalType) -> VitalReading {
        let unit = type.healthKitUnit
        let value = sample.quantity.doubleValue(for: unit)
        
        return VitalReading(
            type: type,
            value: value,
            unit: type.unit,
            timestamp: sample.startDate,
            source: .healthKit
        )
    }
}

// MARK: - VitalType HealthKit Extension

extension VitalType {
    var healthKitQuantityType: HKQuantityType? {
        switch self {
        case .heartRate:
            return HKQuantityType.quantityType(forIdentifier: .heartRate)
        case .bloodPressureSystolic:
            return HKQuantityType.quantityType(forIdentifier: .bloodPressureSystolic)
        case .bloodPressureDiastolic:
            return HKQuantityType.quantityType(forIdentifier: .bloodPressureDiastolic)
        case .bloodOxygen:
            return HKQuantityType.quantityType(forIdentifier: .oxygenSaturation)
        case .bodyTemperature:
            return HKQuantityType.quantityType(forIdentifier: .bodyTemperature)
        case .weight:
            return HKQuantityType.quantityType(forIdentifier: .bodyMass)
        case .steps:
            return HKQuantityType.quantityType(forIdentifier: .stepCount)
        case .bloodGlucose:
            return HKQuantityType.quantityType(forIdentifier: .bloodGlucose)
        case .respiratoryRate:
            return HKQuantityType.quantityType(forIdentifier: .respiratoryRate)
        case .sleepHours:
            return nil // Sleep uses HKCategoryType
        }
    }
    
    var healthKitUnit: HKUnit {
        switch self {
        case .heartRate, .respiratoryRate:
            return HKUnit.count().unitDivided(by: .minute())
        case .bloodPressureSystolic, .bloodPressureDiastolic:
            return HKUnit.millimeterOfMercury()
        case .bloodOxygen:
            return HKUnit.percent()
        case .bodyTemperature:
            return HKUnit.degreeFahrenheit()
        case .weight:
            return HKUnit.pound()
        case .steps:
            return HKUnit.count()
        case .bloodGlucose:
            return HKUnit.gramUnit(with: .milli).unitDivided(by: .literUnit(with: .deci))
        case .sleepHours:
            return HKUnit.hour()
        }
    }
    
    var statisticsOptions: HKStatisticsOptions {
        switch self {
        case .steps:
            return .cumulativeSum
        case .sleepHours:
            return .cumulativeSum
        default:
            return [.discreteAverage, .discreteMin, .discreteMax]
        }
    }
}

// MARK: - HealthKit Error

enum HealthKitError: Error, LocalizedError {
    case notAvailable
    case authorizationDenied
    case unsupportedType
    case queryFailed
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        case .authorizationDenied:
            return "HealthKit authorization was denied"
        case .unsupportedType:
            return "This vital type is not supported by HealthKit"
        case .queryFailed:
            return "Failed to query HealthKit data"
        }
    }
}
