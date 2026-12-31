//
//  StarButtonViewModelTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 31.12.2025.
//

import XCTest
@testable import Countries

/// `StarButton` owns its view model through `@StateObject`, so the object is built once and
/// SwiftUI never refreshes `isFavorite` by rebuilding it. `toggleFavorite()` no longer flips
/// the flag by hand either, which leaves the subscription to `FavoriteListHelper` as the only
/// thing keeping the detail screen's star in sync.
final class StarButtonViewModelTests: XCTestCase {

    var helper: FavoriteListHelper!
    var viewModel: StarButtonViewModel!

    let turkey = Country(code: "TR", name: "Turkey")
    let germany = Country(code: "DE", name: "Germany")

    override func setUp() {
        super.setUp()
        helper = makeIsolatedFavoriteListHelper()
        viewModel = StarButtonViewModel(country: turkey, favoriteListHelper: helper)
    }

    override func tearDown() {
        viewModel = nil
        helper = nil
        super.tearDown()
    }

    func testIsFavoriteStartsFromTheCurrentList() {
        XCTAssertFalse(StarButtonViewModel(country: germany, favoriteListHelper: helper).isFavorite)

        helper.addFavorite(country: germany)

        XCTAssertTrue(StarButtonViewModel(country: germany, favoriteListHelper: helper).isFavorite)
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

    func testTogglingRepeatedlyNeverDuplicatesTheCountry() {
        for _ in 0..<5 {
            viewModel.toggleFavorite()
        }

        XCTAssertTrue(viewModel.isFavorite)
        XCTAssertEqual(helper.favoriteList.map(\.code), ["TR"])
    }

    func testIsFavoriteFollowsChangesMadeSomewhereElse() {
        helper.addFavorite(country: turkey)
        XCTAssertTrue(viewModel.isFavorite,
                      "A favorite added on the list screen must light the detail screen's star")

        helper.removeFavorite(country: turkey)
        XCTAssertFalse(viewModel.isFavorite,
                       "Removing it elsewhere must turn the star off again")
    }

    func testIsFavoriteIgnoresChangesToOtherCountries() {
        helper.addFavorite(country: germany)

        XCTAssertFalse(viewModel.isFavorite)
    }

    /// A stale `true` used to be able to reach `removeFavorite` on an already empty list.
    /// The subscription rules that out, and this pins the guarantee down.
    func testIsFavoriteNeverClaimsAFavoriteTheHelperDoesNotHold() {
        viewModel.toggleFavorite()
        helper.removeFavorite(country: turkey)

        XCTAssertFalse(viewModel.isFavorite)

        viewModel.toggleFavorite()

        XCTAssertTrue(viewModel.isFavorite)
        XCTAssertEqual(helper.favoriteList.map(\.code), ["TR"])
    }

    func testViewModelIsReleasedOnceTheButtonIsGone() {
        var buttonViewModel: StarButtonViewModel? = StarButtonViewModel(country: turkey,
                                                                        favoriteListHelper: helper)
        weak let weakViewModel = buttonViewModel

        buttonViewModel = nil

        XCTAssertNil(weakViewModel, "The subscription must not retain the view model")
    }
}
