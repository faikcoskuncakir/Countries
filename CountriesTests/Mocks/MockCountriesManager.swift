//
//  MockCountriesManager.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest
@testable import Countries

class MockCountriesManager: CountriesManagerProtocol {
    var result: Result<[Country], NetworkErrors> = .success([])
    private(set) var callCount = 0

    func getAllCountries(completionHandler: @escaping (Result<[Country], NetworkErrors>) -> Void) {
        callCount += 1
        completionHandler(result)
    }
}
