//
//  HomeViewModel.swift
//  Countries
//
//  Created by Faik on 4.11.2022.
//
import Foundation

class HomeViewModel: ObservableObject {
    @Published var countries: [Country] = []
    @Published var showAlert: Bool = false
    @Published private(set) var alert: ServiceAlert = .serviceError
    private var countriesManager: CountriesManagerProtocol

    init(countriesManager: CountriesManagerProtocol = CountriesManager()) {
        self.countriesManager = countriesManager
        fetchCountries()
    }

    func fetchCountries() {
        countriesManager.getAllCountries { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let countries):
                    self?.countries = countries
                case .failure(let error):
                    self?.countries = []
                    self?.alert = ServiceAlert(error: error)
                    self?.showAlert = true
                }
            }
        }
    }
}
