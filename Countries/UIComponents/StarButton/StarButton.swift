//
//  StarButton.swift
//  Countries
//
//  Created by Cakir, Faik on 20.02.2025.
//

import SwiftUI

struct StarButton: View {
    // `@StateObject` so the button owns its view model: the object survives the re-renders the
    // parent triggers, and its Combine subscription is set up once instead of on every pass.
    // The view model is built here rather than handed in, so the autoclosure can skip the
    // allocation on every pass after the first.
    @StateObject private var viewModel: StarButtonViewModel
    
    init(country: Country, favoriteListHelper: FavoriteListHelper) {
        _viewModel = StateObject(wrappedValue: StarButtonViewModel(country: country, favoriteListHelper: favoriteListHelper))
    }
    
    var body: some View {
        Image(systemName: "star.fill")
            .font(.title2)
            .padding(.trailing, 2)
            .foregroundColor(viewModel.isFavorite ? .yellow : .black)
            .onTapGesture {
                viewModel.toggleFavorite()
            }
    }
}
