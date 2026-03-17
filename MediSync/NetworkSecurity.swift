import Foundation

/// Minimal network security helpers for HTTPS enforcement and optional certificate pinning.
/// This shows how to create a URLSession with TLS-only configuration and a delegate
/// that can be extended to perform certificate pinning.

final class NetworkSecurity: NSObject, URLSessionDelegate {
    static let shared = NetworkSecurity()

    private override init() {}

    lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        config.tlsMinimumSupportedProtocolVersion = .TLSv12
        return URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }()

    // MARK: - URLSessionDelegate (certificate pinning hook)
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        // Default: perform system trust evaluation
        completionHandler(.performDefaultHandling, nil)

        // To enable certificate pinning:
        // - Inspect challenge.protectionSpace.serverTrust
        // - Extract server certs and compare to bundled cert(s)
        // - If matching, call .useCredential with URLCredential(trust: serverTrust)
        // - Otherwise call .cancelAuthenticationChallenge
    }
}
