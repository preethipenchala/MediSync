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
    func predict(features: [String: MLFeatureValue]) async throws -> [String: MLFeatureValue] {
        guard let model = model else {
            throw PredictorError.modelNotFound
        }

        let input = try MLDictionaryFeatureProvider(dictionary: features as [String: NSObject])
        let output = try await model.prediction(from: input)
        var result: [String: MLFeatureValue] = [:]
        for key in output.featureNames {
            if let value = output.featureValue(for: key) {
                result[key] = value
            }
        }
        return result
    }
}

enum PredictorError: Error {
    case modelNotFound
}
