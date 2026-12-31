//
//  FavoriteLineViewModelTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 31.12.2025.
//

import XCTest
@testable import Countries

/// Same contract as `HomeLineViewModelTests`: `FavoriteLineView` owns its view model through
/// `@StateObject`, so `isFavorite` has to come from the subscription rather than from a rebuild.
final class FavoriteLineViewModelTests: XCTestCase {

    var helper: FavoriteListHelper!
    var viewModel: FavoriteLineViewModel!

    let turkey = Country(code: "TR", name: "Turkey")
    let germany = Country(code: "DE", name: "Germany")

    override func setUp() {
        super.setUp()
        helper = makeIsolatedFavoriteListHelper()
        helper.addFavorite(country: turkey)
        viewModel = FavoriteLineViewModel(country: turkey, favoriteListHelper: helper)
    }

    override func tearDown() {
        viewModel = nil
        helper = nil
        super.tearDown()
    }

    func testIsFavoriteStartsTrueForARowOnTheFavoritesScreen() {
        XCTAssertTrue(viewModel.isFavorite)
    }

    func testRemoveFavoriteUpdatesIsFavoriteImmediately() {
        viewModel.removeFavorite()

        XCTAssertFalse(viewModel.isFavorite,
                       "isFavorite must reflect the removal without waiting for a re-render")
        XCTAssertTrue(helper.favoriteList.isEmpty)
    }

    func testRemoveFavoriteTwiceIsHarmless() {
        helper.addFavorite(country: germany)

        viewModel.removeFavorite()
        viewModel.removeFavorite()

        XCTAssertFalse(viewModel.isFavorite)
        XCTAssertEqual(helper.favoriteList.map(\.code), ["DE"],
                       "A second tap must not take another country down with it")
    }

    func testIsFavoriteFollowsChangesMadeSomewhereElse() {
        helper.removeFavorite(country: turkey)

        XCTAssertFalse(viewModel.isFavorite)
    }
}
