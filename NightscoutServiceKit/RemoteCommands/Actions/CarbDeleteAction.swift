//
//  CarbDeleteAction.swift
//  NightscoutServiceKit
//

import Foundation
import LoopKit

public struct CarbDeleteAction: Codable {

    public let syncIdentifier: String

    public init(syncIdentifier: String) {
        self.syncIdentifier = syncIdentifier
    }
}

extension NightscoutService {
    /// The delegate for remote carb delete and edit; throws when the app does not provide one.
    func remoteCarbEditDelegate() throws -> RemoteCarbEditActionDelegate {
        guard let delegate = serviceDelegate as? RemoteCarbEditActionDelegate else {
            throw RemoteCarbEditUnavailableError()
        }
        return delegate
    }
}

struct RemoteCarbEditUnavailableError: LocalizedError {
    var errorDescription: String? {
        LocalizedString("Remote carb delete and edit are not available", comment: "Remote command error description: carb delete and edit unavailable.")
    }
}
