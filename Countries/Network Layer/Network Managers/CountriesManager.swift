//
//  CountriesManager.swift
//  Countries
//
//  Created by Cakir, Faik on 20.02.2025.
//
import Foundation

protocol CountriesManagerProtocol {
    func getAllCountries(completionHandler: @escaping (Result<[Country], NetworkErrors>) -> Void)
}

final class CountriesManager: CountriesManagerProtocol {
    private let networkService: NetworkServiceProtocol

    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
    }

    func getAllCountries(completionHandler: @escaping (Result<[Country], NetworkErrors>) -> Void) {
        let url = Endpoints.countries.urlString
        let queryItems = [
            URLQueryItem(name: "limit", value: "10")
        ]
        networkService.request(url: url, method: .get, queryItems: queryItems) { (response: Result<CountriesModel, NetworkErrors>) in
            DispatchQueue.main.async {
                completionHandler(response.map(\.data))
            }
        }
    }
}
