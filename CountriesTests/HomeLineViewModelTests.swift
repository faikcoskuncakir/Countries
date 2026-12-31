//
//  HomeLineViewModelTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 31.12.2025.
//

import XCTest
@testable import Countries

/// `HomeLineView` owns its view model through `@StateObject`, so the object is built once and
/// SwiftUI never refreshes `isFavorite` by rebuilding it. These tests pin down the only thing
/// left that can keep the star in sync: the subscription to `FavoriteListHelper`.
final class HomeLineViewModelTests: XCTestCase {

    var helper: FavoriteListHelper!
    var viewModel: HomeLineViewModel!

    let turkey = Country(code: "TR", name: "Turkey")
    let germany = Country(code: "DE", name: "Germany")

    override func setUp() {
        super.setUp()
        helper = makeIsolatedFavoriteListHelper()
        viewModel = HomeLineViewModel(country: turkey, favoriteListHelper: helper)
    }

    override func tearDown() {
        viewModel = nil
        helper = nil
        super.tearDown()
    }

    func testIsFavoriteStartsFromTheCurrentList() {
        XCTAssertFalse(HomeLineViewModel(country: germany, favoriteListHelper: helper).isFavorite)

        helper.addFavorite(country: germany)

        XCTAssertTrue(HomeLineViewModel(country: germany, favoriteListHelper: helper).isFavorite)
    }

    func testToggleFavoriteUpdatesIsFavoriteImmediately() {
        XCTAssertFalse(viewModel.isFavorite)

        viewModel.toggleFavorite()

        XCTAssertTrue(viewModel.isFavorite,
                      "The star must turn on right after the tap, without waiting for a re-render")
        XCTAssertTrue(helper.isFavorite(country: turkey))
    }

    func testTogglingTwiceReturnsToTheOriginalState() {
        viewModel.toggleFavorite()
        viewModel.toggleFavorite()

        XCTAssertFalse(viewModel.isFavorite)
        XCTAssertTrue(helper.favoriteList.isEmpty)
    }

    func testIsFavoriteFollowsChangesMadeSomewhereElse() {
        helper.addFavorite(country: turkey)
        XCTAssertTrue(viewModel.isFavorite, "A favorite added on another screen must light the star")

        helper.removeFavorite(country: turkey)
        XCTAssertFalse(viewModel.isFavorite, "Removing it elsewhere must turn the star off again")
    }

    func testIsFavoriteIgnoresChangesToOtherCountries() {
        helper.addFavorite(country: germany)

        XCTAssertFalse(viewModel.isFavorite)
    }

    /// The view model now lives as long as the row rather than being rebuilt each pass,
    /// so it must still be released when the row goes away.
    func testViewModelIsReleasedOnceTheRowIsGone() {
        var rowViewModel: HomeLineViewModel? = HomeLineViewModel(country: turkey,
                                                                 favoriteListHelper: helper)
        weak let weakViewModel = rowViewModel

        rowViewModel = nil

        XCTAssertNil(weakViewModel, "The subscription must not retain the view model")
    }
}
