//
//  MetalProcessItemListConverter.swift
//  ragnarok-data-converter
//
//  Created by Leon Li on 2026/12/27.
//

import Foundation

struct MetalProcessItemListConverter {
    func convert(from input: URL, to output: URL, for locale: Locale, encoding: String.Encoding? = nil) throws {
        print("Converting metal process item list for \(locale.path)")

        let encoding = encoding ?? locale.preferredEncoding
        let string = try String(contentsOf: input, encoding: encoding)
        let list = metalProcessItemList(from: string)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let jsonData = try encoder.encode(list)
        let jsonURL = output.appendingPathComponents([locale.path, "MetalProcessItemList.json"])

        try FileManager.default.createDirectory(at: jsonURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try jsonData.write(to: jsonURL)
    }

    private func metalProcessItemList(from string: String) -> [String : [String]] {
        let string = string
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        var list: [String : [String]] = [:]
        var currentItemID: Int?
        var currentLines: [String] = []

        for line in string.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = line.trimmingWhitespacesAndNewlines()
            if line.isEmpty || line.hasPrefix("//") {
                continue
            }

            if let itemID = currentItemID {
                if line == "#" {
                    if !currentLines.isEmpty {
                        list[String(format: "%07d", itemID)] = currentLines
                    }
                    currentItemID = nil
                    currentLines = []
                } else if line.hasSuffix("#") {
                    let line = line.dropLast().trimmingWhitespacesAndNewlines()
                    if !line.isEmpty {
                        currentLines.append(line)
                    }
                    if !currentLines.isEmpty {
                        list[String(format: "%07d", itemID)] = currentLines
                    }
                    currentItemID = nil
                    currentLines = []
                } else {
                    currentLines.append(line)
                }
            } else if line.hasSuffix("#"), let itemID = Int(line.dropLast().trimmingWhitespacesAndNewlines()) {
                currentItemID = itemID
                currentLines = []
            }
        }

        if let itemID = currentItemID, !currentLines.isEmpty {
            list[String(format: "%07d", itemID)] = currentLines
        }

        return list
    }
}
