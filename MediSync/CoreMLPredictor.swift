import Foundation
import CoreML

/// A minimal CoreML predictor wrapper. This is a stub that shows how to load models
/// and run predictions off the main thread. Add your `.mlmodel` to the project and
/// replace `DummyInput`/`DummyOutput` with actual model I/O types.
final class CoreMLPredictor {
    static let shared = CoreMLPredictor()
    private var model: MLModel?

    private init() {
        // Lazy load if model filename exists
        if let url = Bundle.main.url(forResource: "Model", withExtension: "mlmodelc") {
            model = try? MLModel(contentsOf: url)
        }
    }

    /// Example generic prediction API
    func predict(features: [String: Any]) async throws -> [String: Any] {
        guard let model = model else {
            throw PredictorError.modelNotFound
        }

        return try await withCheckedThrowingContinuation { cont in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let input = try MLDictionaryFeatureProvider(dictionary: features)
                    let out = try model.prediction(from: input)
                    var result: [String: Any] = [:]
                    for key in out.featureNames {
                        result[key] = out.featureValue(for: key)?.value
                    }
                    cont.resume(returning: result)
                } catch {
                    cont.resume(throwing: error)
                }
            }
        }
    }
}

enum PredictorError: Error {
    case modelNotFound
}
