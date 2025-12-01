//
//  WordCardView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//
import SwiftUI

struct WordCardView: View {
    @ObservedObject var viewModel: WordsPairingViewModel
    var card: PairingGameCard

    // --- 辅助属性：判断是否处于成功配对状态（使用新的状态变量） ---
    private var isCurrentlyMatching: Bool {
        // 检查当前卡片的 pairID 是否在 ViewModel 的成功集合中
        return viewModel.successfulPairIDs.contains(card.pairID)
    }

    // --- 1. 背景颜色 (填充色) ---
    private var backgroundColor: Color {
        if card.isMatched {
            return .clear // 消除状态：透明底
        }
        if card.isFlashing {
            return .red.opacity(0.15) // 错误配对：浅红底
        }
        if isCurrentlyMatching { // <-- 优先检查成功状态
            return .green.opacity(0.15) // 配对正确：浅绿底
        }
        if card.isSelected {
            return .blue.opacity(0.15) // 选定状态：浅蓝底
        }
        return .white // 未选择状态：白底
    }
    
    // --- 2. 边框颜色 (外框色) ---
    private var borderColor: Color {
        if card.isMatched {
            return .clear // 消除状态：透明框
        }
        if card.isFlashing {
            return .red.opacity(0.8) // 错误配对：深红色框
        }
        if isCurrentlyMatching { // <-- 优先检查成功状态
            return .green.opacity(0.8) // 配对正确：深绿色框
        }
        if card.isSelected {
            return .blue.opacity(0.8) // 选定状态：深蓝色框
        }
        return .gray.opacity(0.6) // 未选择状态：灰框
    }
    
    var body: some View {
        Text(card.text)
            .font(.system(size: 16))
            .bold()
            .frame(maxWidth: .infinity, minHeight: 60)
            .padding(.vertical, 8)
            .background(backgroundColor)
            .foregroundColor(card.isMatched ? .clear : .primary)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: 2)
            )
            .opacity(card.isMatched ? 0 : 1)
            .animation(.easeInOut(duration: 0.3), value: card.isMatched)
            .animation(.easeInOut(duration: 0.1), value: card.isFlashing)
            // 确保动画跟随 isCurrentlyMatching 变化
            .animation(.easeInOut(duration: 0.2), value: isCurrentlyMatching)
            .onTapGesture {
                viewModel.cardTapped(card)
            }
            .disabled(card.isMatched || card.isFlashing)
    }
}
