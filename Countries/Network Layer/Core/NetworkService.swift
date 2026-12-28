//
//  NetworkService.swift
//  Countries
//
//  Created by Cakir, Faik on 20.02.2025.
//
import Foundation

protocol NetworkServiceProtocol {
    func request<T: Decodable>(url: String,
                               method: HTTPMethods,
                               queryItems: [URLQueryItem]?,
                               completion: @escaping (Result<T, NetworkErrors>) -> Void)
}

extension NetworkServiceProtocol {
    /// Convenience overload for requests without query items. Protocol requirements
    /// cannot carry default arguments, so it lives here instead.
    func request<T: Decodable>(url: String,
                               method: HTTPMethods,
                               completion: @escaping (Result<T, NetworkErrors>) -> Void) {
        request(url: url, method: method, queryItems: nil, completion: completion)
    }
}

final class NetworkService: NetworkServiceProtocol {
    private let session: URLSessionProtocol
    private let apiKey: String?

    init(session: URLSessionProtocol = URLSession.shared,
         apiKey: String? = APIKeyProvider.apiKey) {
        self.session = session
        self.apiKey = apiKey
    }

    func request<T: Decodable>(url: String,
                               method: HTTPMethods,
                               queryItems: [URLQueryItem]? = nil,
                               completion: @escaping (Result<T, NetworkErrors>) -> Void) {
        guard let apiKey else {
            completion(.failure(.missingAPIKey))
            return
        }
        var components = URLComponents(string: url)
        components?.queryItems = queryItems
        guard let finalURL = components?.url else {
            completion(.failure(.invalidURL))
            return
        }
        var request = URLRequest(url: finalURL)
        request.httpMethod = method.rawValue
        request.setValue(apiKey, forHTTPHeaderField: ServiceConstants.apiKeyHeaderField)

        let dataTask = session.dataTask(with: request) { [weak self] data, response, error in
            if let error {
                completion(.failure(NetworkErrors(underlying: error)))
                return
            }
            if let statusCode = (response as? HTTPURLResponse)?.statusCode,
               !(200..<300).contains(statusCode) {
                completion(.failure(.server(statusCode: statusCode)))
                return
            }
            guard let data, !data.isEmpty else {
                completion(.failure(.invalidData))
                return
            }
            self?.handleResponse(data: data, completion: completion)
        }
        dataTask.resume()
    }

    private func handleResponse<T: Decodable>(data: Data,
                                              completion: @escaping (Result<T, NetworkErrors>) -> Void) {
        do {
            let result = try JSONDecoder().decode(T.self, from: data)
            completion(.success(result))
        } catch {
            completion(.failure(.invalidData))
        }
    }
}
