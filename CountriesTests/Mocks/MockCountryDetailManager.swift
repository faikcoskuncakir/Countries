//
//  MockCountryDetailManager.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class MockCountryDetailManager: CountryDetailManagerProtocol {
    var result: Result<CountryModel, NetworkErrors> = .failure(.invalidData)
    private(set) var capturedCountryCode: String?

    func getCountryDetail(countryCode: String,
                          completionHandler: @escaping (Result<CountryModel, NetworkErrors>) -> Void) {
        capturedCountryCode = countryCode
        completionHandler(result)
    }
}
