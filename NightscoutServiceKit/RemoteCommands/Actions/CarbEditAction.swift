//
//  CarbEditAction.swift
//  NightscoutServiceKit
//

import Foundation

public struct CarbEditAction: Codable {

    public let syncIdentifier: String
    public let amountInGrams: Double
    public let absorptionTime: TimeInterval
    public let foodType: String?
    public let startDate: Date

    public init(syncIdentifier: String, amountInGrams: Double, absorptionTime: TimeInterval, foodType: String? = nil, startDate: Date) {
        self.syncIdentifier = syncIdentifier
        self.amountInGrams = amountInGrams
        self.absorptionTime = absorptionTime
        self.foodType = foodType
        self.startDate = startDate
    }
}
