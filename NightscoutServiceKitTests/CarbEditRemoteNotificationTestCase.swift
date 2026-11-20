//
//  CarbEditRemoteNotificationTestCase.swift
//  NightscoutServiceKitTests
//

import XCTest
@testable import NightscoutServiceKit

final class CarbEditRemoteNotificationTestCase: XCTestCase {

    func testParseCarbEditNotification_ValidPayload_Succeeds() throws {
        let syncIdentifier = "3F2504E0-4F89-11D3-9A0C-0305E82C3301"
        let startDateString = "2023-02-25T20:46:35.778Z"
        let notification: [String: AnyObject] = [
            "remote-address": "::ffff:11.2.44.155" as AnyObject,
            "sent-at": "2023-02-25T20:46:35.778Z" as AnyObject,
            "expiration": "2023-02-25T20:51:35.778Z" as AnyObject,
            "carbs-edit": syncIdentifier as AnyObject,
            "carbs-edit-entry": 22.0 as AnyObject,
            "carbs-edit-absorption-time": 3.0 as AnyObject,
            "carbs-edit-food-type": "🍕" as AnyObject,
            "carbs-edit-start-time": startDateString as AnyObject,
            "otp": "12345" as AnyObject
        ]

        let remoteNotification = try notification.toRemoteNotification()

        let editNotification = try XCTUnwrap(remoteNotification as? CarbEditRemoteNotification)
        XCTAssertEqual(editNotification.syncIdentifier, syncIdentifier)
        XCTAssertEqual(editNotification.amount, 22.0)
        XCTAssertEqual(editNotification.absorptionTime(), TimeInterval(hours: 3.0))
        XCTAssertEqual(editNotification.foodType, "🍕")
        XCTAssertEqual(editNotification.startDate, dateFormatter().date(from: startDateString))
        XCTAssertTrue(editNotification.otpValidationRequired())
        XCTAssertTrue(editNotification.expirationRequired())
        guard case .carbsEdit(let action) = editNotification.toRemoteAction() else {
            return XCTFail("Expected carbsEdit action")
        }
        XCTAssertEqual(action.syncIdentifier, syncIdentifier)
        XCTAssertEqual(action.amountInGrams, 22.0)
        XCTAssertEqual(action.absorptionTime, TimeInterval(hours: 3.0))
        XCTAssertEqual(action.startDate, dateFormatter().date(from: startDateString))
    }

    func testParseCarbEditNotification_FoodTypeAbsent_Succeeds() throws {
        let notification: [String: AnyObject] = [
            "remote-address": "::ffff:11.2.44.155" as AnyObject,
            "sent-at": "2023-02-25T20:46:35.778Z" as AnyObject,
            "expiration": "2023-02-25T20:51:35.778Z" as AnyObject,
            "carbs-edit": "abc" as AnyObject,
            "carbs-edit-entry": 10.0 as AnyObject,
            "carbs-edit-absorption-time": 2.0 as AnyObject,
            "carbs-edit-start-time": "2023-02-25T20:46:35.778Z" as AnyObject,
            "otp": "12345" as AnyObject
        ]

        let editNotification = try XCTUnwrap(try notification.toRemoteNotification() as? CarbEditRemoteNotification)
        XCTAssertNil(editNotification.foodType)
    }

    func testParseCarbEditNotification_MissingStartTime_Throws() throws {
        let notification: [String: AnyObject] = [
            "remote-address": "::ffff:11.2.44.155" as AnyObject,
            "sent-at": "2023-02-25T20:46:35.778Z" as AnyObject,
            "expiration": "2023-02-25T20:51:35.778Z" as AnyObject,
            "carbs-edit": "abc" as AnyObject,
            "carbs-edit-entry": 10.0 as AnyObject,
            "carbs-edit-absorption-time": 2.0 as AnyObject,
            "otp": "12345" as AnyObject
        ]

        XCTAssertThrowsError(try notification.toRemoteNotification())
    }

    func testParseCarbEditNotification_MissingAbsorptionTime_Throws() throws {
        let notification: [String: AnyObject] = [
            "remote-address": "::ffff:11.2.44.155" as AnyObject,
            "sent-at": "2023-02-25T20:46:35.778Z" as AnyObject,
            "expiration": "2023-02-25T20:51:35.778Z" as AnyObject,
            "carbs-edit": "abc" as AnyObject,
            "carbs-edit-entry": 10.0 as AnyObject,
            "carbs-edit-start-time": "2023-02-25T20:46:35.778Z" as AnyObject,
            "otp": "12345" as AnyObject
        ]

        XCTAssertThrowsError(try notification.toRemoteNotification())
    }

    func testParseCarbEditNotification_DoesNotDecodeAsCarbEntry() throws {
        let notification: [String: AnyObject] = [
            "remote-address": "::ffff:11.2.44.155" as AnyObject,
            "carbs-edit": "abc" as AnyObject,
            "carbs-edit-entry": 10.0 as AnyObject,
            "carbs-edit-absorption-time": 2.0 as AnyObject,
            "carbs-edit-start-time": "2023-02-25T20:46:35.778Z" as AnyObject,
            "otp": "12345" as AnyObject
        ]

        XCTAssertFalse(CarbRemoteNotification.includedInNotification(notification))
        XCTAssertTrue(CarbEditRemoteNotification.includedInNotification(notification))
    }

    func dateFormatter() -> ISO8601DateFormatter {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }
}
