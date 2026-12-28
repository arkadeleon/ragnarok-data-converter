//
//  Convert.swift
//  ragnarok-data-converter
//
//  Created by Leon Li on 2025/8/1.
//

import ArgumentParser
import Foundation

struct Convert: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "convert",
        abstract: "Convert Ragnarok Online client resource files into normalized JSON datasets."
    )

    @Argument(transform: { URL(fileURLWithPath: $0, isDirectory: true) })
    var input: URL = URL(fileURLWithPath: "Input", isDirectory: true)

    @Argument(transform: { URL(fileURLWithPath: $0, isDirectory: true) })
    var output: URL = URL(fileURLWithPath: "Output", isDirectory: true)

    func run() throws {
        try convertBrazil()
        try convertChina()
        try convertEurope()
        try convertIndonesia()
        try convertInternational()
        try convertJapan()
        try convertKorea()
        try convertLatinAmerica()
        try convertRussia()
        try convertTaiwan()
        try convertThailand()
    }

    func convertBrazil() throws {
        let root = input.appendingPathIgnoringCase("Brazil")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .ptBR
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/iteminfo_new.lub")),
            to: output, for: .ptBR, encoding: .utf8
        )
        try MapInfoConverter().convert(
            from: .lua(mapInfoURL: root.appendingPathIgnoringCase("System/mapInfo.lub")),
            to: output, for: .ptBR
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .ptBR
        )
        try MessageStringConverter().convert(
            from: .txt(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.txt")),
            to: output, for: .ptBR
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .ptBR
        )
        try MonsterNameConverter().convert(
            from: root.appendingPathIgnoringCase("mobname.txt"),
            to: output, for: .ptBR
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .ptBR
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .ptBR
        )
    }

    func convertChina() throws {
        let root = input.appendingPathIgnoringCase("China")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .zhHans
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/iteminfo_new.lub")),
            to: output, for: .zhHans, encoding: .utf8
        )
        try MapInfoConverter().convert(
            from: .lua(mapInfoURL: root.appendingPathIgnoringCase("System/mapInfo.lub")),
            to: output, for: .zhHans
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .zhHans
        )
        try MessageStringConverter().convert(
            from: .csv(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.csv"), column: 1),
            to: output, for: .zhHans
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .zhHans
        )
        try MonsterNameConverter().convert(
            from: root.appendingPathIgnoringCase("mobname.txt"),
            to: output, for: .zhHans
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .zhHans
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .zhHans
        )
    }

    /// The euRO client keeps one language per subdirectory (`data/german/…`,
    /// `data/luafiles514/german/lua files/…`) and only ships the files that were
    /// actually translated there; everything else lives at the root of `data/`.
    func convertEurope() throws {
        let root = input.appendingPathIgnoringCase("Europe")

        let languages: [(Locale, String)] = [
            (.de, "german"),
            (.fr, "french"),
            (.tr, "turkish"),
        ]

        for (locale, language) in languages {
            let data = root.appendingPathIgnoringCase("data/\(language)")
            let luaFiles = root.appendingPathIgnoringCase("data/luafiles514/\(language)/lua files")

            try BookConverter().convert(
                from: [
                    root.appendingPathIgnoringCase("data/book"),
                    data.appendingPathIgnoringCase("book"),
                ],
                to: output, for: locale
            )
            try ItemInfoConverter().convert(
                from: .txt(
                    displayNameTableURL: data.appendingPathIgnoringCase("idnum2itemdisplaynametable.txt"),
                    descriptionTableURL: data.appendingPathIgnoringCase("idnum2itemdesctable.txt")
                ),
                to: output, for: locale
            )
            try MapInfoConverter().convert(
                from: .txt(mapNameTableURL: data.appendingPathIgnoringCase("mapnametable.txt")),
                to: output, for: locale
            )
            try MessageStringConverter().convert(
                from: .txt(msgStringTableURL: data.appendingPathIgnoringCase("msgstringtable.txt")),
                to: output, for: locale
            )
            try MetalProcessItemListConverter().convert(
                from: data.appendingPathIgnoringCase("metalprocessitemlist.txt"),
                to: output, for: locale
            )

            var skillInfoInput = SkillInfoConverter.Input(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz"))
            skillInfoInput.skillinfolist = luaFiles.appendingPathIgnoringCase("skillinfoz/skillinfolist.lub")
            skillInfoInput.skilldescript = luaFiles.appendingPathIgnoringCase("skillinfoz/skilldescript.lub")
            try SkillInfoConverter().convert(from: skillInfoInput, to: output, for: locale)

            var statusInfoInput = StatusInfoConverter.Input(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon"))
            statusInfoInput.stateiconinfo = luaFiles.appendingPathIgnoringCase("stateicon/stateiconinfo.lub")
            try StatusInfoConverter().convert(from: statusInfoInput, to: output, for: locale)
        }
    }

    func convertIndonesia() throws {
        let root = input.appendingPathIgnoringCase("Indonesia")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .id
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/iteminfo_new.lub")),
            to: output, for: .id, encoding: .utf8
        )
        try MapInfoConverter().convert(
            from: .txt(mapNameTableURL: root.appendingPathIgnoringCase("data/mapnametable.txt")),
            to: output, for: .id
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .id
        )
        try MessageStringConverter().convert(
            from: .txt(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.txt")),
            to: output, for: .id
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .id
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .id
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .id
        )
    }

    func convertInternational() throws {
        let root = input.appendingPathIgnoringCase("International")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .en
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/iteminfo.lub")),
            to: output, for: .en
        )
        try MapInfoConverter().convert(
            from: .lua(mapInfoURL: root.appendingPathIgnoringCase("System/mapInfo.lub")),
            to: output, for: .en
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .en
        )
        try MessageStringConverter().convert(
            from: .txt(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.txt")),
            to: output, for: .en
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .en
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .en
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .en
        )
    }

    func convertJapan() throws {
        let root = input.appendingPathIgnoringCase("Japan")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .ja
        )
        try ItemInfoConverter().convert(
            from: .txt(
                displayNameTableURL: root.appendingPathIgnoringCase("data/idnum2itemdisplaynametable.txt"),
                descriptionTableURL: root.appendingPathIgnoringCase("data/idnum2itemdesctable.txt")
            ),
            to: output, for: .ja
        )
        try MapInfoConverter().convert(
            from: .txt(mapNameTableURL: root.appendingPathIgnoringCase("data/mapnametable.txt")),
            to: output, for: .ja
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .ja
        )
        try MessageStringConverter().convert(
            from: .txt(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.txt")),
            to: output, for: .ja
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .ja
        )
        try MonsterNameConverter().convert(
            from: root.appendingPathIgnoringCase("mobname.txt"),
            to: output, for: .ja
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .ja
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .ja
        )
    }

    func convertKorea() throws {
        let root = input.appendingPathIgnoringCase("Korea")

        try ItemCommonInfoConverter().convert(
            from: root.appendingPathIgnoringCase("System/itemInfo_true.lub"),
            to: output
        )
        try StatusIconConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output
        )

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .ko
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/itemInfo_true.lub")),
            to: output, for: .ko
        )
        try MapInfoConverter().convert(
            from: .lua(mapInfoURL: root.appendingPathIgnoringCase("System/mapInfo_true.lub")),
            to: output, for: .ko
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .ko
        )
        try MessageStringConverter().convert(
            from: .csv(msgStringTableURL: root.appendingPathIgnoringCase("data/MsgStringTable.csv"), column: 1),
            to: output, for: .ko
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .ko
        )
        try MonsterNameConverter().convert(
            from: root.appendingPathIgnoringCase("mobname.txt"),
            to: output, for: .ko
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .ko
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .ko
        )
    }

    /// The latam client is Portuguese at the root and keeps the other languages
    /// under `System/spanish/…` and `data/spanish/LuaFiles514/…` (euRO style), while
    /// message strings only exist in the multi-language CSV.
    func convertLatinAmerica() throws {
        let root = input.appendingPathIgnoringCase("LatinAmerica")

        let languages: [(Locale, String, Int)] = [
            (.es, "spanish", 9),
        ]

        for (locale, language, messageStringColumn) in languages {
            let system = root.appendingPathIgnoringCase("System/\(language)")
            let luaFiles = root.appendingPathIgnoringCase("data/\(language)/LuaFiles514/lua files")

            try BookConverter().convert(
                from: [root.appendingPathIgnoringCase("data/\(language)/book")],
                to: output, for: locale, encoding: .utf8
            )
            try ItemInfoConverter().convert(
                from: .lua(itemInfoURL: system.appendingPathIgnoringCase("iteminfo_new.lub")),
                to: output, for: locale, encoding: .utf8
            )
            try MapInfoConverter().convert(
                from: .lua(mapInfoURL: system.appendingPathIgnoringCase("mapInfo.lub")),
                to: output, for: locale
            )

            var itemRandomOptionNameInput = ItemRandomOptionNameConverter.Input(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo"))
            itemRandomOptionNameInput.addrandomoptionnametable = luaFiles.appendingPathIgnoringCase("datainfo/addrandomoptionnametable.lub")
            try ItemRandomOptionNameConverter().convert(from: itemRandomOptionNameInput, to: output, for: locale)

            try MessageStringConverter().convert(
                from: .csv(msgStringTableURL: root.appendingPathIgnoringCase("data/MsgStringTable_ml.csv"), column: messageStringColumn),
                to: output, for: locale
            )
            try MetalProcessItemListConverter().convert(
                from: root.appendingPathIgnoringCase("data/\(language)/metalprocessitemlist.txt"),
                to: output, for: locale, encoding: .utf8
            )

            var skillInfoInput = SkillInfoConverter.Input(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz"))
            skillInfoInput.skillinfolist = luaFiles.appendingPathIgnoringCase("skillinfoz/skillinfolist.lub")
            skillInfoInput.skilldescript = luaFiles.appendingPathIgnoringCase("skillinfoz/skilldescript.lub")
            try SkillInfoConverter().convert(from: skillInfoInput, to: output, for: locale)

            var statusInfoInput = StatusInfoConverter.Input(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon"))
            statusInfoInput.stateiconinfo = luaFiles.appendingPathIgnoringCase("stateicon/stateiconinfo.lub")
            try StatusInfoConverter().convert(from: statusInfoInput, to: output, for: locale)
        }
    }

    func convertRussia() throws {
        let root = input.appendingPathIgnoringCase("Russia")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .ru
        )
        try ItemInfoConverter().convert(
            from: .txt(
                displayNameTableURL: root.appendingPathIgnoringCase("data/idnum2itemdisplaynametable.txt"),
                descriptionTableURL: root.appendingPathIgnoringCase("data/idnum2itemdesctable.txt")
            ),
            to: output, for: .ru
        )
        try MapInfoConverter().convert(
            from: .txt(mapNameTableURL: root.appendingPathIgnoringCase("data/mapnametable.txt")),
            to: output, for: .ru
        )
        try MessageStringConverter().convert(
            from: .txt(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.txt")),
            to: output, for: .ru
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .ru
        )
        try MonsterNameConverter().convert(
            from: root.appendingPathIgnoringCase("mobname.txt"),
            to: output, for: .ru
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .ru
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .ru
        )
    }

    func convertTaiwan() throws {
        let root = input.appendingPathIgnoringCase("Taiwan")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .zhHant
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/iteminfo_new.lub")),
            to: output, for: .zhHant, encoding: .utf8
        )
        try MapInfoConverter().convert(
            from: .lua(mapInfoURL: root.appendingPathIgnoringCase("System/mapInfo.lub")),
            to: output, for: .zhHant
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .zhHant
        )
        try MessageStringConverter().convert(
            from: .csv(msgStringTableURL: root.appendingPathIgnoringCase("data/MsgStringTable.csv"), column: 1),
            to: output, for: .zhHant
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .zhHant
        )
        try MonsterNameConverter().convert(
            from: root.appendingPathIgnoringCase("mobname.txt"),
            to: output, for: .zhHant
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .zhHant
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .zhHant
        )
    }

    func convertThailand() throws {
        let root = input.appendingPathIgnoringCase("Thailand")

        try BookConverter().convert(
            from: [root.appendingPathIgnoringCase("data/book")],
            to: output, for: .th
        )
        try ItemInfoConverter().convert(
            from: .lua(itemInfoURL: root.appendingPathIgnoringCase("System/itemInfo_new.lub")),
            to: output, for: .th, encoding: .utf8
        )
        try MapInfoConverter().convert(
            from: .lua(mapInfoURL: root.appendingPathIgnoringCase("System/mapInfo.lub")),
            to: output, for: .th
        )
        try ItemRandomOptionNameConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/datainfo")),
            to: output, for: .th
        )
        try MessageStringConverter().convert(
            from: .txt(msgStringTableURL: root.appendingPathIgnoringCase("data/msgstringtable.txt")),
            to: output, for: .th
        )
        try MetalProcessItemListConverter().convert(
            from: root.appendingPathIgnoringCase("data/metalprocessitemlist.txt"),
            to: output, for: .th
        )
        try SkillInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/skillinfoz")),
            to: output, for: .th
        )
        try StatusInfoConverter().convert(
            from: .init(directory: root.appendingPathIgnoringCase("data/luafiles514/lua files/stateicon")),
            to: output, for: .th
        )
    }
}
