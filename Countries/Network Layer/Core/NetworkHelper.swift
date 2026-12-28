//
//  NetworkHelper.swift
//  Countries
//
//  Created by Cakir, Faik on 20.02.2025.
//
import Foundation

enum HTTPMethods: String {
    case get = "GET"
    case post = "POST"
}

enum NetworkErrors: Error, Equatable {
    /// The URL could not be built from the given string and query items.
    case invalidURL
    /// The response body was empty or could not be decoded into the expected model.
    case invalidData
    /// No API key was configured, so the request was not sent.
    case missingAPIKey
    /// The device has no usable connection.
    case noConnection
    /// The request exceeded the session timeout.
    case timeout
    /// The request was cancelled before it finished.
    case cancelled
    /// Any other transport level failure, carrying the underlying description.
    case transport(String)
    /// The server answered with a status code outside 200..<300.
    case server(statusCode: Int)

    /// Non-localized text for logs and debugging. User facing copy lives in Localizable.strings.
    var message: String {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidData: return "Invalid data"
        case .missingAPIKey: return "Missing API key"
        case .noConnection: return "No internet connection"
        case .timeout: return "The request timed out"
        case .cancelled: return "The request was cancelled"
        case .transport(let description): return description
        case .server(let statusCode): return "Server responded with status code \(statusCode)"
        }
    }
}

extension NetworkErrors {
    /// Maps a `URLSession` failure onto the error cases this layer exposes.
    ///
    /// `URLSession` reports failures as `URLError`, never as `NetworkErrors`, so a plain
    /// `as? NetworkErrors` cast would always fail and hide the real cause.
    init(underlying error: Error) {
        switch error {
        case let networkError as NetworkErrors:
            self = networkError
        case let urlError as URLError:
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                self = .noConnection
            case .timedOut:
                self = .timeout
            case .cancelled:
                self = .cancelled
            default:
                self = .transport(urlError.localizedDescription)
            }
        default:
            self = .transport(error.localizedDescription)
        }
    }
}

enum ServiceConstants {
    static let apiKeyHeaderField = "X-RapidAPI-Key"
    static let apiKeyInfoPlistKey = "RAPIDAPI_KEY"
}

/// Reads the API key from the app's Info.plist, which is populated at build time from
/// `Config/Secrets.xcconfig` (git-ignored, see `Config/Secrets.example.xcconfig`).
enum APIKeyProvider {
    static var apiKey: String? {
        guard let key = Bundle.main.object(forInfoDictionaryKey: ServiceConstants.apiKeyInfoPlistKey) as? String,
              !key.isEmpty else {
            return nil
        }
        return key
    }
}
