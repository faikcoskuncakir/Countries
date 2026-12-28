//
//  MockNetworkService.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

/// Stands in for `URLSession` and records the request it was handed, so tests can
/// assert on the URL, the HTTP method and the headers the service builds.
class MockURLSession: URLSessionProtocol {
    var data: Data?
    var response: URLResponse?
    var error: Error?
    private(set) var capturedRequest: URLRequest?
    private(set) var resumeCallCount = 0

    func dataTask(with request: URLRequest,
                  completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTaskProtocol {
        capturedRequest = request
        return MockURLSessionDataTask { [weak self] in
            guard let self else { return }
            self.resumeCallCount += 1
            completionHandler(self.data, self.response, self.error)
        }
    }

    /// Builds an `HTTPURLResponse` for the given status code on the captured or a placeholder URL.
    func makeResponse(statusCode: Int, url: String = "https://example.com") {
        response = HTTPURLResponse(url: URL(string: url)!,
                                   statusCode: statusCode,
                                   httpVersion: nil,
                                   headerFields: nil)
    }
}

class MockURLSessionDataTask: URLSessionDataTaskProtocol {
    private let onResume: () -> Void

    init(onResume: @escaping () -> Void) {
        self.onResume = onResume
    }

    func resume() {
        onResume()
    }
}

/// Stands in for `NetworkService` in manager tests. Holds raw JSON so a single mock can
/// serve any `Decodable` the manager under test asks for.
class MockNetworkService: NetworkServiceProtocol {
    var result: Result<Data, NetworkErrors> = .failure(.invalidData)
    private(set) var capturedURL: String?
    private(set) var capturedMethod: HTTPMethods?
    private(set) var capturedQueryItems: [URLQueryItem]?
    private(set) var requestCallCount = 0

    func request<T: Decodable>(url: String,
                               method: HTTPMethods,
                               queryItems: [URLQueryItem]?,
                               completion: @escaping (Result<T, NetworkErrors>) -> Void) {
        capturedURL = url
        capturedMethod = method
        capturedQueryItems = queryItems
        requestCallCount += 1

        switch result {
        case .success(let data):
            do {
                completion(.success(try JSONDecoder().decode(T.self, from: data)))
            } catch {
                completion(.failure(.invalidData))
            }
        case .failure(let error):
            completion(.failure(error))
        }
    }
}
