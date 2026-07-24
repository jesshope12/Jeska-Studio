//
//  JeskaExportLocation.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 24/07/2026.
//

import Foundation

/// User-facing export destinations for published Collection `.jeska` packages.
enum JeskaExportLocation {
    private static let lastDirectoryDefaultsKey = "jeska.studio.lastPublishDirectoryPath"

    /// Default folder suggested by the publish save panel.
    static var defaultExportsDirectoryURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Documents", isDirectory: true)
            .appendingPathComponent("Jeska Exports", isDirectory: true)
    }

    /// Creates `~/Documents/Jeska Exports/` when missing.
    @discardableResult
    static func ensureDefaultExportsDirectoryExists() throws -> URL {
        let url = defaultExportsDirectoryURL
        try FileManager.default.createDirectory(
            at: url,
            withIntermediateDirectories: true,
            attributes: nil
        )
        return url
    }

    /// Last directory the user published into, falling back to the default exports folder.
    static var preferredDirectoryURL: URL {
        if let path = UserDefaults.standard.string(forKey: lastDirectoryDefaultsKey) {
            let url = URL(fileURLWithPath: path, isDirectory: true)
            var isDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
               isDirectory.boolValue {
                return url
            }
        }
        return defaultExportsDirectoryURL
    }

    /// Remembers the parent directory of a published package for the next save panel.
    static func rememberDirectory(containingPackageAt packageURL: URL) {
        let directoryURL = packageURL.deletingLastPathComponent()
        UserDefaults.standard.set(directoryURL.path, forKey: lastDirectoryDefaultsKey)
    }

    /// Short display path for success UI (e.g. `Documents/Jeska Exports/test 1.jeska`).
    static func displayPath(for packageURL: URL) -> String {
        let path = packageURL.path
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        if path.hasPrefix(home + "/") {
            let relative = String(path.dropFirst(home.count + 1))
            if relative.hasPrefix("Documents/") {
                return relative
            }
            return "~/" + relative
        }
        return packageURL.path
    }
}
