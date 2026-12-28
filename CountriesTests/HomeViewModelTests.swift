//
//  HomeViewModelTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class HomeViewModelTests: XCTestCase {
    var mockCountriesManager: MockCountriesManager!

    override func setUp() {
        super.setUp()
        mockCountriesManager = MockCountriesManager()
    }

    override func tearDown() {
        mockCountriesManager = nil
        super.tearDown()
    }

    /// `HomeViewModel.init` already fetches, so the mock is configured before the view model
    /// is built and each test creates its own instance.
    private func makeViewModel() -> HomeViewModel {
        HomeViewModel(countriesManager: mockCountriesManager)
    }

    func testFetchCountriesSuccess() throws {
        let jsonData = try requireJSONFromFile(name: "CountriesModel+MockResponse")
        let expectedCountries = try JSONDecoder().decode(CountriesModel.self, from: jsonData).data
        mockCountriesManager.result = .success(expectedCountries)

        let viewModel = makeViewModel()
        waitForMainQueue()

        XCTAssertEqual(viewModel.countries, expectedCountries)
        XCTAssertFalse(viewModel.showAlert)
    }

    func testFetchCountriesFailureRaisesAlertAndLeavesTheListEmpty() {
        mockCountriesManager.result = .failure(.server(statusCode: 500))

        let viewModel = makeViewModel()
        waitForMainQueue()

        XCTAssertTrue(viewModel.showAlert)
        XCTAssertTrue(viewModel.countries.isEmpty)
        XCTAssertEqual(viewModel.alert, .serviceError)
    }

    func testMissingAPIKeyRaisesTheSetupAlertInsteadOfTheServiceError() {
        mockCountriesManager.result = .failure(.missingAPIKey)

        let viewModel = makeViewModel()
        waitForMainQueue()

        XCTAssertTrue(viewModel.showAlert)
        XCTAssertEqual(viewModel.alert, .missingAPIKey)
        XCTAssertEqual(viewModel.alert.titleKey, "Missing_API_Key_Title")
        XCTAssertEqual(viewModel.alert.messageKey, "Missing_API_Key_Body")
    }

    func testTransportFailuresMapToTheServiceErrorAlert() {
        for error: NetworkErrors in [.noConnection, .timeout, .invalidData, .invalidURL, .transport("boom")] {
            mockCountriesManager.result = .failure(error)

            let viewModel = makeViewModel()
            waitForMainQueue()

            XCTAssertEqual(viewModel.alert, .serviceError, "\(error) should read as a service error")
        }
    }

    func testAlertKeysAreLocalized() throws {
        let bundle = Bundle(for: HomeViewModel.self)
        for key in [ServiceAlert.serviceError.titleKey,
                    ServiceAlert.serviceError.messageKey,
                    ServiceAlert.missingAPIKey.titleKey,
                    ServiceAlert.missingAPIKey.messageKey] {
            for language in ["en", "tr"] {
                let path = try XCTUnwrap(bundle.path(forResource: language, ofType: "lproj"),
                                         "Missing \(language).lproj")
                let localizedBundle = try XCTUnwrap(Bundle(path: path))
                let value = localizedBundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(value, key, "\(key) has no \(language) translation")
            }
        }
    }

    func testFetchCountriesClearsTheListWhenARefreshFails() throws {
        let jsonData = try requireJSONFromFile(name: "CountriesModel+MockResponse")
        let expectedCountries = try JSONDecoder().decode(CountriesModel.self, from: jsonData).data
        mockCountriesManager.result = .success(expectedCountries)

        let viewModel = makeViewModel()
        waitForMainQueue()
        XCTAssertEqual(viewModel.countries, expectedCountries)

        mockCountriesManager.result = .failure(.noConnection)
        viewModel.fetchCountries()
        waitForMainQueue()

        XCTAssertTrue(viewModel.countries.isEmpty)
        XCTAssertTrue(viewModel.showAlert)
        XCTAssertEqual(mockCountriesManager.callCount, 2, "init plus the explicit refresh")
    }
}
