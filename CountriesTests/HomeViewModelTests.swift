//
//  HomeViewModelTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//

import XCTest
@testable import Countries

class HomeViewModelTests: XCTestCase {
    
    var viewModel: HomeViewModel!
    var mockCountriesManager: MockCountriesManager!
    
    override func setUp() {
        super.setUp()
        mockCountriesManager = MockCountriesManager()
        viewModel = HomeViewModel(countriesManager: mockCountriesManager)
    }
    
    override func tearDown() {
        viewModel = nil
        mockCountriesManager = nil
        super.tearDown()
    }
    
    func testFetchCountriesSuccess() {
        guard let jsonData = loadJSONFromFile(name: "CountriesModel+MockResponse"),
              let expectedCountries = try? JSONDecoder().decode(CountriesModel.self, from: jsonData).data else {
            return XCTFail("Failed to load or decode JSON")
        }

        mockCountriesManager.mockCountries = expectedCountries
        mockCountriesManager.mockError = nil

        let expectation = XCTestExpectation(description: "Fetch countries success")
        
        viewModel.fetchCountries()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertEqual(self.viewModel.countries, expectedCountries)
            XCTAssertFalse(self.viewModel.showAlert)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }
    
    func testFetchCountriesFailure() {
        mockCountriesManager.mockCountries = nil
        mockCountriesManager.mockError = "Error fetching countries"
        
        let expectation = XCTestExpectation(description: "Fetch countries failure")
        
        viewModel.fetchCountries()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertTrue(self.viewModel.showAlert)
            XCTAssertTrue(self.viewModel.countries.isEmpty)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

}
