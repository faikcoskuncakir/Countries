//
//  CountryDetailManagerTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class CountryDetailManagerTests: XCTestCase {
    var countryDetailManager: CountryDetailManager!
    var mockNetworkService: MockNetworkService!

    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        countryDetailManager = CountryDetailManager(networkService: mockNetworkService)
    }

    override func tearDown() {
        countryDetailManager = nil
        mockNetworkService = nil
        super.tearDown()
    }

    func testGetCountryDetailSuccess() throws {
        mockNetworkService.result = .success(try requireJSONFromFile(name: "CountryModel+MockResponse"))
        let expectation = self.expectation(description: "Country detail fetched")
        var received: Result<CountryModel, NetworkErrors>?

        countryDetailManager.getCountryDetail(countryCode: "US") { result in
            received = result
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)

        let country = try XCTUnwrap(received?.successValue).country
        XCTAssertEqual(country.code, "US")
        XCTAssertEqual(country.name, "United States")
        XCTAssertEqual(country.capital, "Washington, D.C.")
        XCTAssertEqual(country.callingCode, "1")
        XCTAssertEqual(country.flagImageURI, "https://example.com/flag.png")
        XCTAssertEqual(country.wikiDataID, "Q30")
        XCTAssertEqual(country.currencyCodes, ["USD"])
    }

    func testGetCountryDetailAppendsCountryCodeToTheEndpoint() {
        let expectation = self.expectation(description: "Request issued")

        countryDetailManager.getCountryDetail(countryCode: "TR") { _ in expectation.fulfill() }
        waitForExpectations(timeout: 1, handler: nil)

        XCTAssertEqual(mockNetworkService.capturedURL, Endpoints.countries.urlString + "TR")
        XCTAssertEqual(mockNetworkService.capturedMethod, .get)
        XCTAssertNil(mockNetworkService.capturedQueryItems)
    }

    func testGetCountryDetailFailurePropagatesTheServiceError() {
        mockNetworkService.result = .failure(.noConnection)
        let expectation = self.expectation(description: "Failure delivered")
        var received: Result<CountryModel, NetworkErrors>?

        countryDetailManager.getCountryDetail(countryCode: "INVALID") { result in
            received = result
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)

        XCTAssertEqual(received?.networkError, .noConnection)
    }

    func testGetCountryDetailWithUnexpectedPayloadFailsAsInvalidData() {
        mockNetworkService.result = .success(Data("{\"unexpected\": true}".utf8))
        let expectation = self.expectation(description: "Decoding failure delivered")
        var received: Result<CountryModel, NetworkErrors>?

        countryDetailManager.getCountryDetail(countryCode: "US") { result in
            received = result
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1, handler: nil)

        XCTAssertEqual(received?.networkError, .invalidData)
    }
}
