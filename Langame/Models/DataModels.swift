//
//  DataModels.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import Foundation

// MARK: - 1. 核心数据结构

// 单个词汇配对（所有游戏共用）
struct WordPair: Identifiable, Hashable {
    let id = UUID() // 唯一标识符
    let english: String
    let finnish: String
}

// 词汇列表（所有游戏共用）
struct VocabularyList: Identifiable, Hashable {
    let id = UUID()
    let name: String // 列表名称 (e.g., "Months")
    let pairs: [WordPair]
}

// 游戏难度枚举（所有游戏共用）
enum GameDifficulty: String, CaseIterable, Identifiable {
    case simple = "简单"
    case normal = "普通"
    case hard = "困难"
    
    var id: String { self.rawValue }
    
    // 根据难度和词汇量计算游戏时间 (秒)
    func timeLimit(totalWords: Int) -> Int {
        let baseTimePerPair = 15 // 基础时间 (秒/对)
        let pairsCount = totalWords / 2
        
        switch self {
        case .simple:
            return pairsCount * baseTimePerPair + 60 // 基础时间 + 1分钟
        case .normal:
            return pairsCount * baseTimePerPair + 30 // 基础时间 + 30秒
        case .hard:
            return pairsCount * baseTimePerPair + 15 // 基础时间 + 15秒
        }
    }
}

// MARK: - 2. 预设词汇数据

extension VocabularyList {
    static let predefinedLists: [VocabularyList] = [
        VocabularyList(name: "月份 (12)", pairs: [
            WordPair(english: "January", finnish: "tammikuu"),
            WordPair(english: "February", finnish: "helmikuu"),
            WordPair(english: "March", finnish: "maaliskuu"),
            WordPair(english: "April", finnish: "huhtikuu"),
            WordPair(english: "May", finnish: "toukokuu"),
            WordPair(english: "June", finnish: "kesäkuu"),
            WordPair(english: "July", finnish: "heinäkuu"),
            WordPair(english: "August", finnish: "elokuu"),
            WordPair(english: "September", finnish: "syyskuu"),
            WordPair(english: "October", finnish: "lokakuu"),
            WordPair(english: "November", finnish: "marraskuu"),
            WordPair(english: "December", finnish: "joulukuu")
        ]),
        VocabularyList(name: "星期 (7)", pairs: [
            WordPair(english: "Monday", finnish: "maanantai"),
            WordPair(english: "Tuesday", finnish: "tiistai"),
            WordPair(english: "Wednesday", finnish: "keskiviikko"),
            WordPair(english: "Thursday", finnish: "torstai"),
            WordPair(english: "Friday", finnish: "perjantai"),
            WordPair(english: "Saturday", finnish: "lauantai"),
            WordPair(english: "Sunday", finnish: "sunnuntai")
        ]),
        VocabularyList(name: "日期顺序 (5)", pairs: [
            WordPair(english: "Day before yesterday", finnish: "toissapäivänä"),
            WordPair(english: "Yesterday", finnish: "eilen"),
            WordPair(english: "Today", finnish: "tänään"),
            WordPair(english: "Tomorrow", finnish: "huomenna"),
            WordPair(english: "Day after tomorrow", finnish: "ylihuomenna")
        ]),
        VocabularyList(name: "时间区间 (8)", pairs: [
            WordPair(english: "Early morning", finnish: "aamunkoitto"),
            WordPair(english: "Morning", finnish: "aamu"),
            WordPair(english: "Daytime", finnish: "päivä"),
            WordPair(english: "Afternoon", finnish: "iltapäivä"),
            WordPair(english: "Evening", finnish: "ilta"),
            WordPair(english: "Night", finnish: "yö"),
            WordPair(english: "Midnight", finnish: "keskiyö"),
            WordPair(english: "Dawn/Pre-dawn", finnish: "aamuyö")
        ]),
    ]
}
