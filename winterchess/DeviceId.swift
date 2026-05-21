//
//  DeviceId.swift
//  winterchess
//
//  Created by Jordi Baldó on 20/05/2026.
//


import Foundation

final class DeviceId {
    private static let key = "device_id"

    static func get() -> String {
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }

        let newId = UUID().uuidString
        UserDefaults.standard.set(newId, forKey: key)
        return newId
    }
}