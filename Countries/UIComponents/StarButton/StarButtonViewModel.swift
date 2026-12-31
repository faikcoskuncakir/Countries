//
//  StarButtonViewModel.swift
//  Countries
//
//  Created by Cakir, Faik on 22.02.2025.
//

import SwiftUI
import Combine

class StarButtonViewModel: ObservableObject {
    @Published var isFavorite: Bool
    let country: Country
    private var favoriteListHelper: FavoriteListHelper
    private var cancellables: Set<AnyCancellable> = []
    
    init(country: Country, favoriteListHelper: FavoriteListHelper) {
        self.country = country
        self.favoriteListHelper = favoriteListHelper
        self.isFavorite = favoriteListHelper.isFavorite(country: country)
        
        // `@Published` publishes in `willSet`, so `favoriteListHelper.favoriteList` still holds
        // the previous array while this runs. The emitted list is the new one, so read that.
        favoriteListHelper.$favoriteList
            .sink { [weak self] updatedList in
                self?.isFavorite = updatedList.contains(country)
            }
            .store(in: &cancellables)
    }
    
    /// `isFavorite` is not flipped here: the subscription above reports the change the
    /// helper makes, which also keeps the button right when the list changes elsewhere.
    func toggleFavorite() {
        if isFavorite {
            favoriteListHelper.removeFavorite(country: country)
        } else {
            favoriteListHelper.addFavorite(country: country)
        }
    }
}
