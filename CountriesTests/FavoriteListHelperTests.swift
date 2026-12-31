//
//  FavoriteListHelperTests.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 31.12.2025.
//

import XCTest
@testable import Countries

final class FavoriteListHelperTests: XCTestCase {

    var helper: FavoriteListHelper!

    let turkey = Country(code: "TR", name: "Turkey")
    let germany = Country(code: "DE", name: "Germany")
    let france = Country(code: "FR", name: "France")

    override func setUp() {
        super.setUp()
        helper = makeIsolatedFavoriteListHelper()
    }

    override func tearDown() {
        helper = nil
        super.tearDown()
    }

    func testRemoveFavoriteOnAnEmptyListDoesNothing() {
        helper.removeFavorite(country: turkey)

        XCTAssertTrue(helper.favoriteList.isEmpty)
    }

    func testRemoveFavoriteKeepsTheListIntactWhenTheCountryIsNotAFavorite() {
        helper.addFavorite(country: turkey)
        helper.addFavorite(country: germany)

        helper.removeFavorite(country: france)

        XCTAssertEqual(helper.favoriteList.map(\.code), ["TR", "DE"],
                       "An unknown country must not take the first favorite down with it")
    }

    func testRemoveFavoriteRemovesOnlyTheGivenCountry() {
        helper.addFavorite(country: turkey)
        helper.addFavorite(country: germany)
        helper.addFavorite(country: france)

        helper.removeFavorite(country: germany)

        XCTAssertEqual(helper.favoriteList.map(\.code), ["TR", "FR"])
        XCTAssertFalse(helper.isFavorite(country: germany))
    }

    func testRemoveFavoriteSyncsTheRemainingListToStorage() {
        helper.addFavorite(country: turkey)
        helper.addFavorite(country: germany)

        helper.removeFavorite(country: turkey)

        XCTAssertEqual(helper.favoriteListStorage.getFavoriteList().map(\.code), ["DE"])
    }

    func testRemoveFavoriteLeavesStorageUntouchedWhenNothingWasRemoved() {
        helper.addFavorite(country: turkey)

        helper.removeFavorite(country: germany)

        XCTAssertEqual(helper.favoriteListStorage.getFavoriteList().map(\.code), ["TR"])
    }

    func testAddFavoriteIgnoresACountryThatIsAlreadyAFavorite() {
        helper.addFavorite(country: turkey)
        helper.addFavorite(country: turkey)

        XCTAssertEqual(helper.favoriteList.map(\.code), ["TR"])
    }
}
