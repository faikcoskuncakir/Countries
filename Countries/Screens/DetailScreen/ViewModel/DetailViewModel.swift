//
//  DetailViewModel.swift
//  Countries
//
//  Created by Faik on 4.11.2022.
//
import Foundation

class DetailViewModel: ObservableObject {
    @Published var country: Country = Country()
    @Published var countryDetail: DataStruct = DataStruct()
    @Published var showAlert: Bool = false
    @Published private(set) var alert: ServiceAlert = .serviceError
    private var countryDetailManager: CountryDetailManagerProtocol

    init(country: Country = Country(),
         countryDetailManager: CountryDetailManagerProtocol = CountryDetailManager()) {
        self.country = country
        self.countryDetailManager = countryDetailManager
    }

    func fetchCountryDetail() {
        countryDetailManager.getCountryDetail(countryCode: country.code) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let countryDetail):
                    self?.countryDetail = countryDetail.country
                case .failure(let error):
                    self?.countryDetail = DataStruct()
                    self?.alert = ServiceAlert(error: error)
                    self?.showAlert = true
                }
            }
        }
    }
}
