//
//  ServiceAlert.swift
//  Countries
//
//  Created by Cakir, Faik on 22.02.2025.
//
import Foundation

/// The alerts a screen can raise after a failed request, each carrying its own
/// Localizable.strings keys. Keeping them apart tells a misconfigured build
/// ("no API key") from a real outage.
enum ServiceAlert: Equatable {
    case serviceError
    case missingAPIKey

    init(error: NetworkErrors) {
        switch error {
        case .missingAPIKey:
            self = .missingAPIKey
        default:
            self = .serviceError
        }
    }

    var titleKey: String {
        switch self {
        case .serviceError: return "Service_Error_Title"
        case .missingAPIKey: return "Missing_API_Key_Title"
        }
    }

    var messageKey: String {
        switch self {
        case .serviceError: return "Service_Error_Body"
        case .missingAPIKey: return "Missing_API_Key_Body"
        }
    }
}
