//
//  CountryDetailManager.swift
//  Countries
//
//  Created by Cakir, Faik on 20.02.2025.
//
import Foundation

protocol CountryDetailManagerProtocol {
    func getCountryDetail(countryCode: String,
                          completionHandler: @escaping (Result<CountryModel, NetworkErrors>) -> Void)
}

final class CountryDetailManager: CountryDetailManagerProtocol {
    private let networkService: NetworkServiceProtocol

    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
    }

    func getCountryDetail(countryCode: String,
                          completionHandler: @escaping (Result<CountryModel, NetworkErrors>) -> Void) {
        let url = Endpoints.countries.urlString + countryCode
        networkService.request(url: url, method: .get) { (response: Result<CountryModel, NetworkErrors>) in
            completionHandler(response)
        }
    }
}
