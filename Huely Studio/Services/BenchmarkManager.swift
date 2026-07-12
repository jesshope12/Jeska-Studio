//
//  BenchmarkManager.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Development-only Benchmark Artwork Suite controls.
///
/// The suite is read-only discovery and validation. It never mutates engines,
/// export packages, or generation behaviour.
enum BenchmarkSuite {
    #if DEBUG
    static var isEnabled = true
    #else
    static var isEnabled = false
    #endif
}

/// Discovers and validates the committed Benchmark Artwork Suite.
///
/// Does not run the generation pipeline. Future phases may add runners that
/// consume validated entries without changing engine logic here.
nonisolated enum BenchmarkManager {
    /// Required category folders for a complete suite layout.
    static let requiredCategories: [String] = [
        "Architecture",
        "Complex",
        "Flowers",
        "High Detail",
        "Landscapes",
        "Low Detail",
        "Pets",
        "Portraits",
        "Simple",
        "Vehicles",
        "Wildlife",
    ].sorted()

    enum LoadError: Error, LocalizedError, Equatable {
        case rootMissing(path: String)
        case manifestMissing(path: String)
        case manifestDecodeFailed(String)
        case duplicateIdentifier(String)
        case emptyIdentifier
        case invalidEntry(identifier: String, reason: String)

        var errorDescription: String? {
            switch self {
            case .rootMissing(let path):
                "Benchmark Artwork root missing at \(path)"
            case .manifestMissing(let path):
                "Benchmark manifest missing at \(path)"
            case .manifestDecodeFailed(let detail):
                "Benchmark manifest could not be decoded: \(detail)"
            case .duplicateIdentifier(let id):
                "Duplicate benchmark identifier: \(id)"
            case .emptyIdentifier:
                "Benchmark entry has an empty identifier"
            case .invalidEntry(let identifier, let reason):
                "Invalid benchmark entry \(identifier): \(reason)"
            }
        }
    }

    /// Resolves the suite root beside `TestAssets` under the app source root.
    static var benchmarkRootURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Benchmark Artwork")
    }

    static var manifestURL: URL {
        benchmarkRootURL.appendingPathComponent("manifest.json")
    }

    /// Loads and normalises the suite manifest (entries sorted by identifier).
    static func loadManifest(
        rootURL: URL = benchmarkRootURL
    ) throws -> BenchmarkManifest {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: rootURL.path) else {
            throw LoadError.rootMissing(path: rootURL.path)
        }

        let manifestPath = rootURL.appendingPathComponent("manifest.json")
        guard fileManager.fileExists(atPath: manifestPath.path) else {
            throw LoadError.manifestMissing(path: manifestPath.path)
        }

        let data: Data
        do {
            data = try Data(contentsOf: manifestPath)
        } catch {
            throw LoadError.manifestDecodeFailed(error.localizedDescription)
        }

        let decoder = JSONDecoder()
        let decoded: BenchmarkManifest
        do {
            decoded = try decoder.decode(BenchmarkManifest.self, from: data)
        } catch {
            throw LoadError.manifestDecodeFailed(error.localizedDescription)
        }

        return try normalised(decoded)
    }

    /// Validates folder structure and referenced assets; returns a report.
    static func validateSuite(
        rootURL: URL = benchmarkRootURL
    ) -> BenchmarkReport {
        let fileManager = FileManager.default
        var messages: [String] = []

        guard fileManager.fileExists(atPath: rootURL.path) else {
            return BenchmarkReport(
                benchmarkCount: 0,
                categoryCount: 0,
                isValid: false,
                missingAssets: [],
                missingCategories: requiredCategories,
                manifestVersion: nil,
                validationMessages: [
                    "Benchmark Artwork root missing at \(rootURL.path)."
                ]
            )
        }

        let missingCategories = requiredCategories.filter { category in
            let url = rootURL.appendingPathComponent(category, isDirectory: true)
            var isDirectory: ObjCBool = false
            let exists = fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory)
            return !(exists && isDirectory.boolValue)
        }

        if missingCategories.isEmpty {
            messages.append("All required category folders are present.")
        } else {
            messages.append(
                "Missing category folders: \(missingCategories.joined(separator: ", "))."
            )
        }

        let manifest: BenchmarkManifest
        do {
            manifest = try loadManifest(rootURL: rootURL)
            messages.append("Manifest loaded (version \(manifest.version)).")
        } catch {
            messages.append(error.localizedDescription)
            return BenchmarkReport(
                benchmarkCount: 0,
                categoryCount: 0,
                isValid: false,
                missingAssets: [],
                missingCategories: missingCategories,
                manifestVersion: nil,
                validationMessages: messages
            )
        }

        var missingAssets: [String] = []
        for entry in manifest.entries {
            let assetURL = rootURL
                .appendingPathComponent(entry.category, isDirectory: true)
                .appendingPathComponent(entry.filename)
            if !fileManager.fileExists(atPath: assetURL.path) {
                missingAssets.append(entry.relativeAssetPath)
            }
        }
        missingAssets.sort()

        if missingAssets.isEmpty {
            messages.append("All manifest assets are present.")
        } else {
            messages.append(
                "Missing \(missingAssets.count) asset(s): \(missingAssets.joined(separator: ", "))."
            )
        }

        let isValid = missingCategories.isEmpty && missingAssets.isEmpty
        if isValid {
            messages.append("Benchmark suite validation passed.")
        } else {
            messages.append("Benchmark suite validation failed.")
        }

        return BenchmarkReport(
            benchmarkCount: manifest.entries.count,
            categoryCount: manifest.categories.count,
            isValid: isValid,
            missingAssets: missingAssets,
            missingCategories: missingCategories,
            manifestVersion: manifest.version,
            validationMessages: messages
        )
    }

    // MARK: - Normalisation

    private static func normalised(_ manifest: BenchmarkManifest) throws -> BenchmarkManifest {
        var seen = Set<String>()
        var normalisedEntries: [BenchmarkEntry] = []

        for entry in manifest.entries {
            let identifier = entry.identifier.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !identifier.isEmpty else {
                throw LoadError.emptyIdentifier
            }
            if seen.contains(identifier) {
                throw LoadError.duplicateIdentifier(identifier)
            }
            seen.insert(identifier)

            let category = entry.category.trimmingCharacters(in: .whitespacesAndNewlines)
            let filename = entry.filename.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !category.isEmpty else {
                throw LoadError.invalidEntry(identifier: identifier, reason: "empty category")
            }
            guard !filename.isEmpty else {
                throw LoadError.invalidEntry(identifier: identifier, reason: "empty filename")
            }
            if filename.contains("/") || filename.contains(":") {
                throw LoadError.invalidEntry(
                    identifier: identifier,
                    reason: "filename must be a single path component"
                )
            }

            normalisedEntries.append(
                BenchmarkEntry(
                    identifier: identifier,
                    displayName: entry.displayName.trimmingCharacters(in: .whitespacesAndNewlines),
                    category: category,
                    filename: filename,
                    expectedPaletteSize: entry.expectedPaletteSize,
                    expectedDifficulty: entry.expectedDifficulty,
                    notes: entry.notes,
                    creationDate: entry.creationDate.trimmingCharacters(in: .whitespacesAndNewlines),
                    version: entry.version.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            )
        }

        normalisedEntries.sort { $0.identifier < $1.identifier }

        return BenchmarkManifest(
            version: manifest.version.trimmingCharacters(in: .whitespacesAndNewlines),
            entries: normalisedEntries
        )
    }
}
