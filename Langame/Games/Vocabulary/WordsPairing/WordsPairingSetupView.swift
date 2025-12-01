//
//  WordsPairingSetupView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

struct WordsPairingSetupView: View {
    // 跟踪选定的列表
    @State private var selectedLists: Set<VocabularyList> = []
    // 跟踪选定的难度
    @State private var selectedDifficulty: GameDifficulty = .normal
    
    // 计算所有选定列表的总词汇对数
    private var totalPairsCount: Int {
        selectedLists.reduce(0) { $0 + $1.pairs.count }
    }
    
    // 从选定的列表中展平并随机化所有词汇对
    private var allSelectedPairs: [WordPair] {
        selectedLists.flatMap { $0.pairs }.shuffled()
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            // --- 词汇列表选择区 ---
            Text("选择词汇列表 (\(totalPairsCount) 对已选)")
                .font(.headline)
                .padding(.top)
            
            // 全选/取消全选按钮
            HStack {
                Button("全选") {
                    selectedLists = Set(VocabularyList.predefinedLists)
                }
                Spacer()
                Button("取消全选") {
                    selectedLists = []
                }
            }
            .padding(.horizontal)
            
            List {
                ForEach(VocabularyList.predefinedLists, id: \.self) { list in
                    HStack {
                        Text("\(list.name) (\(list.pairs.count) 对)")
                        Spacer()
                        if selectedLists.contains(list) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        toggleListSelection(list)
                    }
                }
            }
            .frame(height: 300)
            .cornerRadius(10)
            
            // --- 难度选择区 ---
            VStack(alignment: .leading) {
                Text("选择难度")
                    .font(.headline)
                
                Picker("Difficulty", selection: $selectedDifficulty) {
                    ForEach(GameDifficulty.allCases) { difficulty in
                        Text(difficulty.rawValue).tag(difficulty)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)
            
            Spacer()
            
            // --- 开始游戏按钮 ---
            NavigationLink(destination: WordsPairingGameView(selectedPairs: allSelectedPairs, difficulty: selectedDifficulty)) {
                Text("开始游戏 (\(selectedDifficulty.rawValue))")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(totalPairsCount > 0 ? Color.blue : Color.gray)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .disabled(totalPairsCount == 0) // 没有选词汇时禁用
        }
        .navigationTitle("配对游戏设置")
    }
    
    private func toggleListSelection(_ list: VocabularyList) {
        if selectedLists.contains(list) {
            selectedLists.remove(list)
        } else {
            selectedLists.insert(list)
        }
    }
}

