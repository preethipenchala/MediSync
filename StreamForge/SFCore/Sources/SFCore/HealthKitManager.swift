import Foundation
import Combine
#if canImport(HealthKit)
import HealthKit
#endif

@available(iOS 13.0, macOS 10.15, *)
@MainActor
public final class HealthKitManager: ObservableObject {
    public static let shared = HealthKitManager()
#if canImport(HealthKit)
    public let store = HKHealthStore()
#endif
    @Published public private(set) var isAuthorized: Bool = false

    private init() {}

    public func requestAuthorization() async throws {
#if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable() else { isAuthorized = false; return }
        guard let quantityType = HKObjectType.quantityType(forIdentifier: .heartRate) else { isAuthorized = false; return }
        let types: Set<HKObjectType> = [quantityType]
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            store.requestAuthorization(toShare: nil, read: types) { success, error in
                DispatchQueue.main.async {
                    self.isAuthorized = success
                    if let error = error { continuation.resume(throwing: error) }
                    else { continuation.resume(returning: ()) }
                }
            }
        }
#else
        // HealthKit not available on this platform; mark as unauthorized
        isAuthorized = false
#endif
    }

    public func readLatestHeartRate() async throws -> Any? {
#if canImport(HealthKit)
        guard let sampleType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return nil }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Any?, Error>) in
            let query = HKSampleQuery(sampleType: sampleType, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, results, error in
                if let err = error { continuation.resume(throwing: err); return }
                continuation.resume(returning: results?.first)
            }
            store.execute(query)
        }
#else
        return nil
#endif
    }
}
