//
//  XCTestCase+Extensions.swift
//  CountriesTests
//
//  Created by Cakir, Faik on 23.02.2025.
//
import XCTest

@testable import Countries

extension Result where Failure == NetworkErrors {
    /// The failure value, so assertions on the error case read as a single line.
    var networkError: NetworkErrors? {
        guard case .failure(let error) = self else { return nil }
        return error
    }

    /// The success value, so assertions on the happy path read as a single line.
    var successValue: Success? {
        guard case .success(let value) = self else { return nil }
        return value
    }
}

extension XCTestCase {
    /// A `FavoriteListHelper` starting from an empty list and backed by an in-memory
    /// UserDefaults, so tests neither read from nor write to the simulator's real defaults.
    func makeIsolatedFavoriteListHelper() -> FavoriteListHelper {
        let helper = FavoriteListHelper()
        helper.favoriteListStorage = FavoriteListStorage(userDefaults: MockUserDefaults())
        helper.favoriteList = []
        return helper
    }

    func loadJSONFromFile(name: String) -> Data? {
        guard let path = Bundle(for: type(of: self)).path(forResource: name, ofType: "json") else {
            print("File not found")
            return nil
        }
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            return data
        } catch {
            print("Error loading file: \(error)")
            return nil
        }
    }

    /// Fails the test instead of returning nil, so callers get a usable `Data` and a clear message.
    func requireJSONFromFile(name: String,
                             file: StaticString = #filePath,
                             line: UInt = #line) throws -> Data {
        try XCTUnwrap(loadJSONFromFile(name: name),
                      "Failed to load \(name).json from the test bundle",
                      file: file,
                      line: line)
    }

    /// Waits for work already queued on the main queue to run.
    ///
    /// The view models hand their results back via `DispatchQueue.main.async`. Because the
    /// main queue is FIFO, a block enqueued after the call under test runs after that work,
    /// which makes the wait deterministic rather than a timed guess.
    func waitForMainQueue(timeout: TimeInterval = 1.0,
                          file: StaticString = #filePath,
                          line: UInt = #line) {
        let expectation = expectation(description: "Main queue drained")
        DispatchQueue.main.async { expectation.fulfill() }
        let result = XCTWaiter.wait(for: [expectation], timeout: timeout)
        if result != .completed {
            XCTFail("Main queue did not drain within \(timeout)s", file: file, line: line)
        }
    }
}
