//
//  WordsPairingGridView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

struct WordsPairingGridView: View {
    @ObservedObject var viewModel: WordsPairingViewModel // 引用新的 ViewModel 名称
    
    var body: some View {
        HStack(spacing: 15) {
            // 左列：英语单词 (取前5个显示)
            VStack(spacing: 10) {
                Text("英语单词")
                    .font(.headline)
                ForEach(viewModel.englishCards.prefix(5)) { card in
                    WordCardView(viewModel: viewModel, card: card)
                }
                Spacer() // 确保只有5排被显示
            }
            
            // 右列：芬兰语单词 (取前5个显示)
            VStack(spacing: 10) {
                Text("芬兰语单词")
                    .font(.headline)
                ForEach(viewModel.finnishCards.prefix(5)) { card in
                    WordCardView(viewModel: viewModel, card: card)
                }
                Spacer() // 确保只有5排被显示
            }
        }
        .padding()
    }
}

