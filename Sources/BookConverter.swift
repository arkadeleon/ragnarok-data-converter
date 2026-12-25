//
//  BookConverter.swift
//  ragnarok-data-converter
//
//  Created by Leon Li on 2026/12/25.
//

import Foundation

struct Book: Codable {
    var backgroundColor: String?
    var pages: [String]
}

struct BookConverter {
    func convert(from directories: [URL], to output: URL, for locale: Locale, encoding: String.Encoding? = nil) throws {
        print("Converting book for \(locale.path)")

        let preferredEncoding = encoding ?? locale.preferredEncoding
        var books: [String : Book] = [:]

        for directory in directories {
            guard FileManager.default.fileExists(atPath: directory.path) else {
                continue
            }

            let fileURLs = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])

            for fileURL in fileURLs {
                guard fileURL.pathExtension.lowercased() == "txt",
                      let bookID = Int(fileURL.deletingPathExtension().lastPathComponent) else {
                    continue
                }

                let data = try Data(contentsOf: fileURL)
                let text = decodeBookText(data, for: locale, preferredEncoding: preferredEncoding)
                let key = String(format: "%07d", bookID)
                books[key] = parseBookInfo(from: text)
            }
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let jsonData = try encoder.encode(books)
        let jsonURL = output.appendingPathComponents([locale.path, "Book.json"])

        try FileManager.default.createDirectory(at: jsonURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try jsonData.write(to: jsonURL)
    }

    private func decodeBookText(_ rawData: Data, for locale: Locale, preferredEncoding: String.Encoding) -> String {
        var data = rawData
        while data.last == 0 {
            data.removeLast()
        }

        let utf8BOM: [UInt8] = [0xEF, 0xBB, 0xBF]
        if data.starts(with: utf8BOM) {
            data.removeFirst(utf8BOM.count)
        }

        if let utf8 = String(data: data, encoding: .utf8) {
            return utf8
        }

        let singleByteEncodings: Set<String.Encoding> = [.cp1251, .cp1252, .cp1254]
        if singleByteEncodings.contains(preferredEncoding),
           let cp949 = String(data: data, encoding: .cp949),
           looksLikeKoreanCP949(cp949, locale: locale) {
            return cp949
        }

        if locale == .id, let cp874 = String(data: data, encoding: .cp874), looksLikeThaiCP874(cp874) {
            return cp874
        }

        var strictEncodings: [String.Encoding] = [preferredEncoding]
        for candidate in [locale.preferredEncoding, .cp949] where !strictEncodings.contains(candidate) {
            strictEncodings.append(candidate)
        }
        for encoding in strictEncodings {
            if let string = String(data: data, encoding: encoding) {
                return string
            }
        }

        var converted: NSString?
        let options: [StringEncodingDetectionOptionsKey : Any] = [
            .suggestedEncodingsKey: [preferredEncoding.rawValue],
            .useOnlySuggestedEncodingsKey: true,
            .allowLossyKey: true,
        ]
        let usedEncoding = NSString.stringEncoding(for: data, encodingOptions: options, convertedString: &converted, usedLossyConversion: nil)
        if usedEncoding != 0, let converted {
            return converted as String
        }

        return String(data: data, encoding: .isoLatin1) ?? ""
    }

    private func looksLikeKoreanCP949(_ string: String, locale: Locale) -> Bool {
        var hangulCount = 0
        var highSymbolCount = 0
        var nonASCIICount = 0

        for scalar in string.unicodeScalars where scalar.value > 0x7F {
            nonASCIICount += 1
            if (0xAC00...0xD7A3).contains(scalar.value) {
                hangulCount += 1
            } else if scalar.value >= 0x2000 {
                highSymbolCount += 1
            }
        }

        guard nonASCIICount > 0 else {
            return false
        }
        if hangulCount >= 2 && Double(hangulCount) / Double(nonASCIICount) >= 0.3 {
            return true
        }
        if (locale == .en || locale == .id) && (hangulCount + highSymbolCount) == nonASCIICount {
            return true
        }
        return false
    }

    private func looksLikeThaiCP874(_ string: String) -> Bool {
        var thaiCount = 0
        var nonASCIICount = 0

        for scalar in string.unicodeScalars where scalar.value > 0x7F {
            nonASCIICount += 1
            if (0x0E01...0x0E5B).contains(scalar.value) {
                thaiCount += 1
            }
        }

        return thaiCount >= 10 && Double(thaiCount) / Double(nonASCIICount) >= 0.9
    }

    private func parseBookInfo(from text: String, linesPerPage: Int = 19) -> Book {
        let normalized = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        var lines = normalized.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)

        var backgroundColor: String?
        if let firstLine = lines.first, firstLine.hasPrefix("%"), firstLine.count >= 7 {
            let hexStart = firstLine.index(after: firstLine.startIndex)
            let hexEnd = firstLine.index(hexStart, offsetBy: 6)
            let hexString = String(firstLine[hexStart..<hexEnd])
            if Int(hexString, radix: 16) != nil {
                backgroundColor = "#\(hexString.uppercased())"
                lines.removeFirst()
            }
        }

        var pages: [String] = []
        var index = 0
        while index < lines.count {
            let end = min(index + linesPerPage, lines.count)
            pages.append(lines[index..<end].joined(separator: "\n"))
            index = end
        }

        return Book(backgroundColor: backgroundColor, pages: pages.isEmpty ? [""] : pages)
    }
}
