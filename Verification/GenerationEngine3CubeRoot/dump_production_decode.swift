//
//  dump_production_decode.swift
//  Test-only harness. Calls the production Swift decoder.
//  Does not implement decodeTransfer.
//

import Foundation

@main
enum DumpProductionDecode {
    static func main() {
        let arguments = CommandLine.arguments
        guard arguments.count == 3 else {
            fputs("usage: dump_production_decode <import|canonical-raster> <output-prefix>\n", stderr)
            exit(1)
        }

        let mode = arguments[1]
        let prefix = arguments[2]
        var table = ""
        var bits = ""
        var report = "channel encoded_bits decode_bits\n"

        for channel in 0...255 {
            let encoded: Double
            switch mode {
            case "import":
                encoded = Double(channel) / 255.0
            case "canonical-raster":
                encoded = Double(Float(channel) / 255.0)
            default:
                fputs("unknown mode \(mode)\n", stderr)
                exit(1)
            }
            let linear = GenerationEngine3PhysicalRasterMath.decodeTransfer(encoded)
            table += String(format: "%d %016llx %016llx\n", channel, encoded.bitPattern, linear.bitPattern)
            bits += String(format: "%016llx\n", linear.bitPattern)
            report += String(format: "%d %016llx %016llx\n", channel, encoded.bitPattern, linear.bitPattern)
        }

        do {
            try table.write(toFile: prefix + ".table.txt", atomically: true, encoding: .utf8)
            try bits.write(toFile: prefix + ".decode-bits.txt", atomically: true, encoding: .utf8)
            try report.write(toFile: prefix + ".report.txt", atomically: true, encoding: .utf8)
        } catch {
            fputs("failed to write decode tables: \(error)\n", stderr)
            exit(1)
        }
    }
}
