//
//  FavoriteLineView.swift
//  Countries
//
//  Created by Cakir, Faik on 20.02.2025.
//

import SwiftUI

struct FavoriteLineView: View {
    
    // `@StateObject` so the row owns its view model: the object survives the re-renders the
    // parent triggers, and its Combine subscription is set up once instead of on every pass.
    @StateObject private var viewModel: FavoriteLineViewModel
    
    init(country: Country, favoriteListHelper: FavoriteListHelper) {
        _viewModel = StateObject(wrappedValue: FavoriteLineViewModel(country: country, favoriteListHelper: favoriteListHelper))
    }

    var body: some View {
        HStack {
            Text(viewModel.country.name)
                .foregroundColor(.black)
            Spacer()
            Image(systemName: "star.fill")
                .font(.title)
                .foregroundColor(.yellow)
                .onTapGesture {
                    viewModel.removeFavorite()
                }
        }
        .padding()
        .frame(width: UIScreen.main.bounds.width / 1.1, height: UIScreen.main.bounds.width / 7)
        .background(Color.gray)
        .cornerRadius(20)
    }
}
