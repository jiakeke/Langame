//
//  WordsPairingViewModel.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//


import Foundation
import SwiftUI
import Combine

// MARK: - 卡片状态模型（特定于配对游戏）
struct PairingGameCard: Identifiable {
    enum CardSide {
        case english
        case finnish
    }
    
    let id: UUID = UUID()
    let pairID: UUID // 用于配对的唯一ID (继承自 WordPair)
    let text: String
    let side: CardSide
    var isMatched: Bool = false
    var isSelected: Bool = false
    var isFlashing: Bool = false // 用于短暂的错误提示
}

// MARK: - 视图模型
class WordsPairingViewModel: ObservableObject {
    @Published var englishCards: [PairingGameCard] = []
    @Published var finnishCards: [PairingGameCard] = []
    
    @Published var selectedEnglishCardID: UUID?
    @Published var selectedFinnishCardID: UUID?
    
    @Published var successfulPairIDs: Set<UUID> = []
    
    @Published var comboCount: Int = 0 // 连击计数器
    
    private var allPairs: [WordPair]
    private let displayLimit = 5
    
    private var totalAvailablePairs: Int = 0 // 【新增】游戏总词汇对数
    private var matchedPairsCount: Int = 0 // 【新增】已匹配词汇对数
    
    // 【新增】只读计算属性：用于 UI 进度条
    var progress: Double {
        if totalAvailablePairs == 0 {
            return 0.0
        }
        return Double(matchedPairsCount) / Double(totalAvailablePairs)
    }
    
    init(allPairs: [WordPair]) {
        self.allPairs = allPairs.shuffled()
        self.totalAvailablePairs = allPairs.count // <-- 初始化总对数
        loadNextBatch()
    }
    
    // 加载下一批要显示的卡片
    func loadNextBatch() {
        // ... (不变) ...
        cleanupMatchedCards()
        
        let currentPairCount = englishCards.filter { !$0.isMatched }.count
        let pairsNeeded = displayLimit - currentPairCount
        
        guard pairsNeeded > 0, !allPairs.isEmpty else { return }
        
        let newPairs = allPairs.prefix(pairsNeeded)
        allPairs.removeFirst(newPairs.count)
        
        var newEnglishCards: [PairingGameCard] = []
        var newFinnishCards: [PairingGameCard] = []
        
        for pair in newPairs {
            newEnglishCards.append(PairingGameCard(pairID: pair.id, text: pair.english, side: .english))
            newFinnishCards.append(PairingGameCard(pairID: pair.id, text: pair.finnish, side: .finnish))
        }
        
        englishCards.append(contentsOf: newEnglishCards)
        finnishCards.append(contentsOf: newFinnishCards)
        
        englishCards.shuffle()
        finnishCards.shuffle()
    }
    
    // 清理已配对的卡片
    private func cleanupMatchedCards() {
        englishCards.removeAll { $0.isMatched }
        finnishCards.removeAll { $0.isMatched }
    }
    
    // 处理卡片点击 (逻辑不变)
    func cardTapped(_ card: PairingGameCard) {
        guard !card.isMatched else { return }
        
        if card.side == .english {
            if card.id == selectedEnglishCardID {
                updateCardSelection(id: card.id, in: &englishCards, isSelected: false)
                selectedEnglishCardID = nil
            } else {
                resetSelection(side: .english)
                selectedEnglishCardID = card.id
                updateCardSelection(id: card.id, in: &englishCards, isSelected: true)
            }
        } else { // Finnish side
            if card.id == selectedFinnishCardID {
                updateCardSelection(id: card.id, in: &finnishCards, isSelected: false)
                selectedFinnishCardID = nil
            } else {
                resetSelection(side: .finnish)
                selectedFinnishCardID = card.id
                updateCardSelection(id: card.id, in: &finnishCards, isSelected: true)
            }
        }
        
        checkMatch()
    }
    
    // 辅助函数 (逻辑不变)
    private func updateCardSelection(id: UUID, in cards: inout [PairingGameCard], isSelected: Bool) {
        if let index = cards.firstIndex(where: { $0.id == id }) {
            cards[index].isSelected = isSelected
        }
    }

    // 辅助函数 (逻辑不变)
    private func resetSelection(side: PairingGameCard.CardSide) {
        if side == .english, let oldID = selectedEnglishCardID {
            updateCardSelection(id: oldID, in: &englishCards, isSelected: false)
        } else if side == .finnish, let oldID = selectedFinnishCardID {
            updateCardSelection(id: oldID, in: &finnishCards, isSelected: false)
        }
    }
    
    // 检查配对 (包含连击逻辑)
    private func checkMatch() {
        guard let engID = selectedEnglishCardID,
              let finID = selectedFinnishCardID,
              let englishCard = englishCards.first(where: { $0.id == engID }),
              let finnishCard = finnishCards.first(where: { $0.id == finID })
        else {
            return
        }
        
        let currentEngID = selectedEnglishCardID!
        let currentFinID = selectedFinnishCardID!
        
        selectedEnglishCardID = nil
        selectedFinnishCardID = nil
        
        if englishCard.pairID == finnishCard.pairID {
            // **匹配成功**
            
            // 【连击逻辑】
            comboCount += 1
            
            let matchedPairID = englishCard.pairID
            
            self.markAsSuccessful(engID: currentEngID, finID: currentFinID, pairID: matchedPairID)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    self.markAsMatched(englishCard.id, finnishCard.id)
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.successfulPairIDs.remove(matchedPairID)
                    self.loadNextBatch()
                }
            }
        } else {
            // **匹配失败**
            
            // 【连击逻辑】
            comboCount = 0
            
            self.markAsFailed(engID: currentEngID, finID: currentFinID)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                 withAnimation(.easeInOut(duration: 0.1)) {
                    self.resetSelectionsAfterFailure(engID: currentEngID, finID: currentFinID)
                 }
            }
        }
    }
    
    // 成功处理：设置绿色状态并清除 isSelected
    private func markAsSuccessful(engID: UUID, finID: UUID, pairID: UUID) {
        successfulPairIDs.insert(pairID)
        
        if let index = englishCards.firstIndex(where: { $0.id == engID }) {
            englishCards[index].isSelected = false
        }
        if let index = finnishCards.firstIndex(where: { $0.id == finID }) {
            finnishCards[index].isSelected = false
        }
    }
    
    // 成功处理：标记卡片为已匹配 (启动渐隐)
    private func markAsMatched(_ engID: UUID, _ finID: UUID) {
        // 【进度逻辑】
        matchedPairsCount += 1
        
        if let engIndex = englishCards.firstIndex(where: { $0.id == engID }) {
            englishCards[engIndex].isMatched = true
        }
        if let finIndex = finnishCards.firstIndex(where: { $0.id == finID }) {
            finnishCards[finIndex].isMatched = true
        }
    }
    
    // 失败处理：设置红色状态并清除 isSelected
    private func markAsFailed(engID: UUID, finID: UUID) {
        if let engIndex = englishCards.firstIndex(where: { $0.id == engID }) {
            englishCards[engIndex].isSelected = false
            englishCards[engIndex].isFlashing = true
        }
        if let finIndex = finnishCards.firstIndex(where: { $0.id == finID }) {
            finnishCards[finIndex].isSelected = false
            finnishCards[finIndex].isFlashing = true
        }
    }

    // 失败处理：清除红色闪烁状态
    private func resetSelectionsAfterFailure(engID: UUID, finID: UUID) {
        if let engIndex = englishCards.firstIndex(where: { $0.id == engID }) {
            englishCards[engIndex].isFlashing = false
        }
        if let finIndex = finnishCards.firstIndex(where: { $0.id == finID }) {
            finnishCards[finIndex].isFlashing = false
        }
    }
    
    // 检查游戏是否完成
    var isGameOver: Bool {
        return allPairs.isEmpty && englishCards.isEmpty
    }
}
