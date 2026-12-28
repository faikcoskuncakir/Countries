//
//  DetailViewModelTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class DetailViewModelTests: XCTestCase {
    var mockCountryDetailManager: MockCountryDetailManager!
    var viewModel: DetailViewModel!

    override func setUp() {
        super.setUp()
        mockCountryDetailManager = MockCountryDetailManager()
        viewModel = DetailViewModel(country: Country(code: "US", name: "United States"),
                                    countryDetailManager: mockCountryDetailManager)
    }

    override func tearDown() {
        viewModel = nil
        mockCountryDetailManager = nil
        super.tearDown()
    }

    func testFetchCountryDetailPublishesTheDetailForTheSelectedCountry() throws {
        let jsonData = try requireJSONFromFile(name: "CountryModel+MockResponse")
        mockCountryDetailManager.result = .success(try JSONDecoder().decode(CountryModel.self, from: jsonData))

        viewModel.fetchCountryDetail()
        waitForMainQueue()

        XCTAssertEqual(mockCountryDetailManager.capturedCountryCode, "US")
        XCTAssertEqual(viewModel.countryDetail.name, "United States")
        XCTAssertEqual(viewModel.countryDetail.capital, "Washington, D.C.")
        XCTAssertEqual(viewModel.countryDetail.currencyCodes, ["USD"])
    }

    func testFetchCountryDetailFailureLeavesTheDetailEmptyAndRaisesAnAlert() {
        mockCountryDetailManager.result = .failure(.server(statusCode: 404))

        viewModel.fetchCountryDetail()
        waitForMainQueue()

        XCTAssertEqual(viewModel.countryDetail.name, "")
        XCTAssertEqual(viewModel.countryDetail.capital, "")
        XCTAssertTrue(viewModel.showAlert)
        XCTAssertEqual(viewModel.alert, .serviceError)
    }

    func testMissingAPIKeyRaisesTheSetupAlertInsteadOfTheServiceError() {
        mockCountryDetailManager.result = .failure(.missingAPIKey)

        viewModel.fetchCountryDetail()
        waitForMainQueue()

        XCTAssertTrue(viewModel.showAlert)
        XCTAssertEqual(viewModel.alert, .missingAPIKey)
    }

    func testSuccessfulFetchRaisesNoAlert() throws {
        let jsonData = try requireJSONFromFile(name: "CountryModel+MockResponse")
        mockCountryDetailManager.result = .success(try JSONDecoder().decode(CountryModel.self, from: jsonData))

        viewModel.fetchCountryDetail()
        waitForMainQueue()

        XCTAssertFalse(viewModel.showAlert)
    }
}
