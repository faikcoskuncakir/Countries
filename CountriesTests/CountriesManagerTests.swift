//
//  CountriesManagerTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class CountriesManagerTests: XCTestCase {
    var countriesManager: CountriesManager!
    var mockNetworkService: MockNetworkService!

    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        countriesManager = CountriesManager(networkService: mockNetworkService)
    }

    override func tearDown() {
        countriesManager = nil
        mockNetworkService = nil
        super.tearDown()
    }

    func testGetAllCountriesSuccess() throws {
        mockNetworkService.result = .success(try requireJSONFromFile(name: "CountriesModel+MockResponse"))
        let expectation = self.expectation(description: "Countries fetched")
        var received: Result<[Country], NetworkErrors>?

        countriesManager.getAllCountries { result in
            received = result
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)

        let countries = try XCTUnwrap(received?.successValue)
        XCTAssertEqual(countries.count, 2)
        XCTAssertEqual(countries.first?.name, "United States")
        XCTAssertEqual(countries.last?.name, "Turkey")
    }

    func testGetAllCountriesRequestsCountriesEndpointWithLimit() {
        let expectation = self.expectation(description: "Request issued")

        countriesManager.getAllCountries { _ in expectation.fulfill() }
        waitForExpectations(timeout: 1, handler: nil)

        XCTAssertEqual(mockNetworkService.capturedURL, Endpoints.countries.urlString)
        XCTAssertEqual(mockNetworkService.capturedMethod, .get)
        XCTAssertEqual(mockNetworkService.capturedQueryItems, [URLQueryItem(name: "limit", value: "10")])
    }

    func testGetAllCountriesFailurePropagatesTheServiceError() {
        mockNetworkService.result = .failure(.server(statusCode: 429))
        let expectation = self.expectation(description: "Failure delivered")
        var received: Result<[Country], NetworkErrors>?

        countriesManager.getAllCountries { result in
            received = result
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)

        XCTAssertEqual(received?.networkError, .server(statusCode: 429))
    }

    func testGetAllCountriesCallsBackOnTheMainThread() {
        let expectation = self.expectation(description: "Completion on main thread")

        DispatchQueue.global().async {
            self.countriesManager.getAllCountries { _ in
                XCTAssertTrue(Thread.isMainThread)
                expectation.fulfill()
            }
        }
        waitForExpectations(timeout: 1, handler: nil)
    }
}
