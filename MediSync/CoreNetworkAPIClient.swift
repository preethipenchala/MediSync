//
//  APIClient.swift
//  MedSync Pro - Network Layer
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - API Client Protocol

protocol APIClient: Sendable {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
    func request(_ endpoint: Endpoint) async throws
}

// MARK: - API Client Implementation

actor APIClientImpl: APIClient {
    // MARK: - Properties
    
    private let baseURL = URL(string: "https://api.medsync.com/v1")!
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    // MARK: - Initialization
    
    init(session: URLSession = .shared) {
        self.session = session
        
        self.decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        self.encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
    }
    
    // MARK: - Public Methods
    
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let urlRequest = try await buildURLRequest(for: endpoint)
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            try validateResponse(httpResponse, data: data)
            
            // For mock/development, return mock data if API is not available
            if httpResponse.statusCode >= 500 {
                return try provideMockData(for: endpoint)
            }
            
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                print("❌ Decoding error: \(error)")
                throw NetworkError.decodingFailed(error)
            }
        } catch let error as NetworkError {
            throw error
        } catch {
            // In development, return mock data on network failure
            print("⚠️ Network request failed, using mock data: \(error)")
            return try provideMockData(for: endpoint)
        }
    }
    
    func request(_ endpoint: Endpoint) async throws {
        let urlRequest = try await buildURLRequest(for: endpoint)
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            try validateResponse(httpResponse, data: data)
        } catch let error as NetworkError {
            throw error
        } catch {
            print("⚠️ Network request failed: \(error)")
            // For DELETE/POST without response, we can ignore in development
        }
    }
    
    // MARK: - Private Methods
    
    // NOTE: This function needs to be async because it calls async APIs (Keychain access)
    private func buildURLRequest(for endpoint: Endpoint) async throws -> URLRequest {
        let url = baseURL.appendingPathComponent(endpoint.path)
        var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        
        // Add query parameters
        if let queryParameters = endpoint.queryParameters, !queryParameters.isEmpty {
            components?.queryItems = queryParameters.map {
                URLQueryItem(name: $0.key, value: "\($0.value)")
            }
        }
        
        guard let finalURL = components?.url else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = endpoint.method.rawValue
        request.timeoutInterval = 30
        
        // Add headers
        var headers = endpoint.headers ?? [:]
        headers["Content-Type"] = "application/json"
        headers["Accept"] = "application/json"
        
        // Add auth token if available
        if let token = await KeychainManager.shared.getAuthToken() {
            headers["Authorization"] = "Bearer \(token)"
        }
        
        headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        
        // Add body
        if let body = endpoint.body {
            request.httpBody = try encoder.encode(body)
        }
        
        return request
    }
    
    private func validateResponse(_ response: HTTPURLResponse, data: Data) throws {
        switch response.statusCode {
        case 200...299:
            return
        case 401:
            throw NetworkError.unauthorized
        case 403:
            throw NetworkError.forbidden
        case 404:
            throw NetworkError.notFound
        case 400...499:
            throw NetworkError.clientError(response.statusCode, data)
        case 500...599:
            throw NetworkError.serverError(response.statusCode)
        default:
            throw NetworkError.unknown
        }
    }
    
    // MARK: - Mock Data Provider (For Development)
    
    private func provideMockData<T: Decodable>(for endpoint: Endpoint) throws -> T {
        // Return mock data based on endpoint
        let mockData: Any
        
        switch endpoint.path {
        case let path where path.contains("appointments"):
            mockData = Appointment.mockAppointments
        case let path where path.contains("doctors"):
            mockData = Doctor.mockDoctors
        case let path where path.contains("prescriptions"):
            mockData = Prescription.mockPrescriptions
        case let path where path.contains("vitals"):
            mockData = VitalReading.mockReadings(for: .heartRate, days: 7)
        case let path where path.contains("patient"):
            mockData = Patient.mockPatient
        default:
            throw NetworkError.mockDataNotAvailable
        }
        
        // Convert to JSON and decode as T
        let jsonData: Data
        if let arr = mockData as? [Appointment] {
            jsonData = try encoder.encode(arr)
        } else if let arr = mockData as? [Doctor] {
            jsonData = try encoder.encode(arr)
        } else if let arr = mockData as? [Prescription] {
            jsonData = try encoder.encode(arr)
        } else if let arr = mockData as? [VitalReading] {
            jsonData = try encoder.encode(arr)
        } else if let patient = mockData as? Patient {
            jsonData = try encoder.encode(patient)
        } else {
            throw NetworkError.mockDataNotAvailable
        }
        
        return try decoder.decode(T.self, from: jsonData)
    }
}

// MARK: - HTTP Method

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - Endpoint

struct Endpoint {
    let path: String
    let method: HTTPMethod
    let queryParameters: [String: Any]?
    let headers: [String: String]?
    let body: AnyEncodable?
    
    init(
        path: String,
        method: HTTPMethod = .get,
        queryParameters: [String: Any]? = nil,
        headers: [String: String]? = nil,
        body: AnyEncodable? = nil
    ) {
        self.path = path
        self.method = method
        self.queryParameters = queryParameters
        self.headers = headers
        self.body = body
    }
}

// MARK: - API Endpoints

extension Endpoint {
    // MARK: - Auth
    
    static func login(email: String, password: String) -> Endpoint {
        let body: [String: AnyEncodable] = ["email": AnyEncodable(email), "password": AnyEncodable(password)]
        return Endpoint(path: "auth/login", method: .post, body: AnyEncodable(body))
    }
    
    static func register(patient: Patient, password: String) -> Endpoint {
        let body: [String: AnyEncodable] = ["patient": AnyEncodable(patient), "password": AnyEncodable(password)]
        return Endpoint(path: "auth/register", method: .post, body: AnyEncodable(body))
    }
    
    static func logout() -> Endpoint {
        Endpoint(path: "auth/logout", method: .post)
    }
    
    // MARK: - Appointments
    
    static func appointments() -> Endpoint {
        Endpoint(path: "appointments")
    }
    
    static func appointment(id: UUID) -> Endpoint {
        Endpoint(path: "appointments/\(id.uuidString)")
    }
    
    static func bookAppointment(_ appointment: Appointment) -> Endpoint {
        Endpoint(path: "appointments", method: .post, body: AnyEncodable(appointment))
    }
    
    static func cancelAppointment(id: UUID) -> Endpoint {
        Endpoint(path: "appointments/\(id.uuidString)", method: .delete)
    }
    
    static func doctors(specialization: String? = nil) -> Endpoint {
        var params: [String: Any]? = nil
        if let spec = specialization {
            params = ["specialization": spec]
        }
        return Endpoint(path: "doctors", queryParameters: params)
    }
    
    // MARK: - Vitals
    
    static func vitals(type: VitalType, days: Int) -> Endpoint {
        let params: [String: Any] = ["type": type.rawValue, "days": days]
        return Endpoint(path: "vitals", queryParameters: params)
    }
    
    static func saveVital(_ reading: VitalReading) -> Endpoint {
        Endpoint(path: "vitals", method: .post, body: AnyEncodable(reading))
    }
    
    // MARK: - Prescriptions
    
    static func prescriptions() -> Endpoint {
        Endpoint(path: "prescriptions")
    }
    
    static func prescription(id: UUID) -> Endpoint {
        Endpoint(path: "prescriptions/\(id.uuidString)")
    }
    
    // MARK: - Patient
    
    static func patient(id: UUID) -> Endpoint {
        Endpoint(path: "patients/\(id.uuidString)")
    }
    
    static func updatePatient(_ patient: Patient) -> Endpoint {
        Endpoint(path: "patients/\(patient.id.uuidString)", method: .put, body: AnyEncodable(patient))
    }
}

// MARK: - Network Error

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case clientError(Int, Data)
    case serverError(Int)
    case decodingFailed(Error)
    case encodingFailed(Error)
    case noInternetConnection
    case timeout
    case unknown
    case mockDataNotAvailable
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .unauthorized:
            return "Unauthorized. Please log in again."
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .clientError(let code, _):
            return "Client error: \(code)"
        case .serverError(let code):
            return "Server error: \(code)"
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .encodingFailed(let error):
            return "Failed to encode request: \(error.localizedDescription)"
        case .noInternetConnection:
            return "No internet connection"
        case .timeout:
            return "Request timed out"
        case .unknown:
            return "An unknown error occurred"
        case .mockDataNotAvailable:
            return "Mock data not available for this endpoint"
        }
    }
}

// MARK: - AnyEncodable Helper

struct AnyEncodable: Encodable {
    private let encode: (Encoder) throws -> Void
    
    init<T: Encodable>(_ wrapped: T) {
        encode = { encoder in
            try wrapped.encode(to: encoder)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        try encode(encoder)
    }
}
