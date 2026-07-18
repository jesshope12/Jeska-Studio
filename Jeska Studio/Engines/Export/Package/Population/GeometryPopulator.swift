//
//  GeometryPopulator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Populates `geometry.bin` from exported regions, label map, and region geometry.
nonisolated enum GeometryPopulator {
    static func populate(from context: JeskaPackageExportContext) throws -> Data {
        try GeometryBinaryEncoder.encode(
            package: context.package,
            labelMap: context.labelMap,
            regions: context.regions
        )
    }
}
