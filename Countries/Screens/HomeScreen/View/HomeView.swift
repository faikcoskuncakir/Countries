//
//  HomeView.swift
//  Countries
//
//  Created by Faik on 4.11.2022.
//

import SwiftUI

struct HomeView: View {
    
    @StateObject private var homeViewModel = HomeViewModel()
    @EnvironmentObject var favoriteListHelper: FavoriteListHelper
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack {
                    ForEach(homeViewModel.countries) { country in
                        NavigationLink(
                            destination: DetailView(viewModel: DetailViewModel(country: country)),
                            label: {
                                HomeLineView(country: country, favoriteListHelper: favoriteListHelper)
                            }
                        )
                    }
                }
                .padding(.top)
                .alert(LocalizedStringKey(homeViewModel.alert.titleKey), isPresented: ($homeViewModel.showAlert)) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text(LocalizedStringKey(homeViewModel.alert.messageKey))
                }
            }
            .navigationBarTitle("Countries_Home_Page", displayMode: .inline)
        }
    }
}
