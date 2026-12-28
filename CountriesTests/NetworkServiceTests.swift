//
//  NetworkServiceTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class NetworkServiceTests: XCTestCase {
    private let testAPIKey = "test-api-key"
    var mockSession: MockURLSession!
    var networkService: NetworkService!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()
        networkService = NetworkService(session: mockSession, apiKey: testAPIKey)
    }

    override func tearDown() {
        mockSession = nil
        networkService = nil
        super.tearDown()
    }

    // MARK: - Request building

    func testRequestCarriesURLQueryItemsMethodAndAPIKey() throws {
        mockSession.data = try requireJSONFromFile(name: "CountriesModel+MockResponse")
        let expectation = self.expectation(description: "Request sent")

        networkService.request(url: "https://example.com/countries",
                               method: .get,
                               queryItems: [URLQueryItem(name: "limit", value: "10")]) { (_: Result<CountriesModel, NetworkErrors>) in
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)

        let request = try XCTUnwrap(mockSession.capturedRequest)
        XCTAssertEqual(request.url?.absoluteString, "https://example.com/countries?limit=10")
        XCTAssertEqual(request.httpMethod, HTTPMethods.get.rawValue)
        XCTAssertEqual(request.value(forHTTPHeaderField: ServiceConstants.apiKeyHeaderField), testAPIKey)
        XCTAssertEqual(mockSession.resumeCallCount, 1)
    }

    func testRequestWithoutAPIKeyFailsBeforeSending() {
        let serviceWithoutKey = NetworkService(session: mockSession, apiKey: nil)
        let expectation = self.expectation(description: "Missing API key")

        serviceWithoutKey.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .missingAPIKey)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
        XCTAssertNil(mockSession.capturedRequest, "No request should be sent without an API key")
    }

    func testRequestWithInvalidURLFailsBeforeSending() {
        let expectation = self.expectation(description: "Invalid URL")

        networkService.request(url: "https://exa mple.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .invalidURL)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
        XCTAssertNil(mockSession.capturedRequest)
    }

    // MARK: - Responses

    func testRequestWithValidResponse() throws {
        mockSession.data = try requireJSONFromFile(name: "CountriesModel+MockResponse")
        mockSession.makeResponse(statusCode: 200)
        let expectation = self.expectation(description: "Valid response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            switch result {
            case .success(let model):
                XCTAssertEqual(model.data.count, 2)
                XCTAssertEqual(model.data.first?.name, "United States")
                XCTAssertEqual(model.data.last?.name, "Turkey")
                XCTAssertEqual(model.data.first?.currencyCodes, ["USD"])
                XCTAssertEqual(model.data.last?.currencyCodes, ["TRY"])
                XCTAssertEqual(model.data.first?.wikiDataID, "Q30")
            case .failure(let error):
                XCTFail("Expected success but got \(error)")
            }
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testRequestWithInvalidData() {
        mockSession.data = "{\"invalid\": \"json\"}".data(using: .utf8)!
        let expectation = self.expectation(description: "Invalid data response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .invalidData)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testRequestWithEmptyData() {
        mockSession.data = Data()
        let expectation = self.expectation(description: "Empty data response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .invalidData)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    // MARK: - Status codes

    func testUnauthorizedStatusCodeIsReportedAsServerError() throws {
        // A body that would decode fine must still fail when the status code says otherwise.
        mockSession.data = try requireJSONFromFile(name: "CountriesModel+MockResponse")
        mockSession.makeResponse(statusCode: 401)
        let expectation = self.expectation(description: "401 response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .server(statusCode: 401))
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testRateLimitStatusCodeIsReportedAsServerError() {
        mockSession.data = "{\"message\":\"Too many requests\"}".data(using: .utf8)
        mockSession.makeResponse(statusCode: 429)
        let expectation = self.expectation(description: "429 response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .server(statusCode: 429))
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testServerErrorStatusCodeIsReportedWithItsCode() {
        mockSession.makeResponse(statusCode: 500)
        let expectation = self.expectation(description: "500 response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .server(statusCode: 500))
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    // MARK: - Transport errors

    func testOfflineURLErrorIsMappedToNoConnection() {
        mockSession.error = URLError(.notConnectedToInternet)
        let expectation = self.expectation(description: "Offline response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .noConnection)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testTimeoutURLErrorIsMappedToTimeout() {
        mockSession.error = URLError(.timedOut)
        let expectation = self.expectation(description: "Timeout response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .timeout)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testUnknownURLErrorKeepsItsDescription() {
        let urlError = URLError(.cannotFindHost)
        mockSession.error = urlError
        let expectation = self.expectation(description: "Transport error response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .transport(urlError.localizedDescription))
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }

    func testNonURLErrorIsMappedToTransport() {
        let error = NSError(domain: "NetworkError", code: 1, userInfo: nil)
        mockSession.error = error
        let expectation = self.expectation(description: "NSError response")

        networkService.request(url: "https://example.com", method: .get) { (result: Result<CountriesModel, NetworkErrors>) in
            XCTAssertEqual(result.networkError, .transport(error.localizedDescription))
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)
    }
}
