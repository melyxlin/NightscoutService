//
//  CarbDeleteRemoteNotification.swift
//  NightscoutServiceKit
//

import Foundation
import LoopKit

public struct CarbDeleteRemoteNotification: RemoteNotification, RemoteCarbChangeNotification, Codable {

    public let syncIdentifier: String
    public let remoteAddress: String
    public let expiration: Date?
    public let sentAtValue: Date?
    public let otp: String?
    public let enteredBy: String?
    public let encryptedReturnNotification: String?

    enum CodingKeys: String, CodingKey {
        case syncIdentifier = "carbs-delete"
        case remoteAddress = "remote-address"
        case expiration = "expiration"
        case sentAtValue = "sent-at"
        case otp = "otp"
        case enteredBy = "entered-by"
        case encryptedReturnNotification = "encrypted_return_notification"
    }

    func toRemoteAction() -> Action {
        return .carbsDelete(CarbDeleteAction(syncIdentifier: syncIdentifier))
    }

    func otpValidationRequired() -> Bool {
        return true
    }

    func expirationRequired() -> Bool {
        return true
    }

    public static func includedInNotification(_ notification: [String: Any]) -> Bool {
        return notification["carbs-delete"] != nil
    }
}

/// Followers read this to know which remote commands this build accepts.
enum RemoteNotificationCapabilities {
    static let supported: [String] = ["carbs-delete", "carbs-edit"]
}

/// Carb delete and edit commands. They require `expiration` and `sent-at`, which
/// `RemoteCommandValidator` checks before the OTP.
protocol RemoteCarbChangeNotification: RemoteCarbChangeOptionalSentAt {
    var expiration: Date? { get }
    func expirationRequired() -> Bool
}

/// `RemoteNotification.sentAt` is `Date?` in NightscoutService and `Date` with the remote_window
/// customization; these two extensions provide whichever the protocol requires.
protocol RemoteCarbChangeSentAt {
    var sentAtValue: Date? { get }
}

protocol RemoteCarbChangeOptionalSentAt: RemoteCarbChangeSentAt {}

extension RemoteCarbChangeSentAt {
    /// Only read after validation has required `sent-at`.
    var sentAt: Date { sentAtValue ?? .distantPast }
}

extension RemoteCarbChangeOptionalSentAt {
    var sentAt: Date? { sentAtValue }
}

enum RemoteCarbChangeValidationError: LocalizedError {
    case missingExpiration
    case missingSentAt

    var errorDescription: String? {
        switch self {
        case .missingExpiration:
            return LocalizedString("Missing expiration", comment: "Remote command error description: missing expiration.")
        case .missingSentAt:
            return LocalizedString("Missing sent-at time", comment: "Remote command error description: missing sent-at.")
        }
    }
}
