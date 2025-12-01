//
//  WordsPairingGameView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI
import Combine

struct WordsPairingGameView: View {
    @StateObject var viewModel: WordsPairingViewModel
    
    @State private var timeRemaining: Int
    @State private var gameCountdown: Int = 3
    let timer = Timer.publish(every: 1, on: .main, in:.common).autoconnect()
    
    @State private var gameStarted = false
    @Environment(\.dismiss) var dismiss // 用于退出当前视图
    
    init(selectedPairs: [WordPair], difficulty: GameDifficulty) {
        let totalWords = selectedPairs.count * 2
        let initialTimeLimit = difficulty.timeLimit(totalWords: totalWords)
        
        self._timeRemaining = State(initialValue: initialTimeLimit)
        self._viewModel = StateObject(wrappedValue: WordsPairingViewModel(allPairs: selectedPairs))
    }
    
    var body: some View {
        ZStack {
            if !gameStarted {
                // --- 3秒倒计时动画 (不变) ---
                VStack {
                    Spacer()
                    Text(gameCountdown > 0 ? "\(gameCountdown)" : "GO!")
                        .font(.system(size: 150, weight: .bold))
                        .foregroundColor(.blue)
                        .scaleEffect(gameCountdown > 0 ? 1.0 : 0.8)
                        .animation(.easeInOut(duration: 0.5), value: gameCountdown)
                    Spacer()
                }
                .onAppear {
                    gameCountdown = 3
                }
                .transition(.opacity)
            } else {
                // --- 游戏主界面 ---
                VStack(spacing: 15) {
                    
                    // 【顶部控制栏：退出按钮 + 进度条】
                    VStack(spacing: 5) {
                        HStack {
                            // 退出按钮 (小 X)
                            Button {
                                dismiss() // 返回上一个视图
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.gray)
                            }
                            
                            // 进度条
                            ProgressView(value: viewModel.progress)
                                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 10)
                                
                            // 进度百分比 (可选)
                            Text("\(Int(viewModel.progress * 100))%")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)
                        
                        // 【状态栏：连击次数和计时器】
                        HStack {
                            Text("连击: \(viewModel.comboCount)")
                                .font(.title2)
                                .bold()
                                .foregroundColor(viewModel.comboCount > 0 ? .orange : .gray)
                            
                            Spacer()
                            
                            Text("时间: \(timeRemaining)s")
                                .font(.title2)
                                .bold()
                                .foregroundColor(timeRemaining <= 10 ? .red : .primary)
                        }
                        .padding(.horizontal)
                    }
                    
                    // 单词配对网格 (核心游戏区)
                    WordsPairingGridView(viewModel: viewModel)
                    
                    if viewModel.isGameOver {
                         // 游戏胜利提示
                         Spacer()
                         Text("恭喜！所有单词配对成功！")
                             .font(.title)
                             .foregroundColor(.green)
                         Button("返回设置") {
                             dismiss()
                         }
                         .padding()
                         .buttonStyle(.borderedProminent)
                         Spacer()
                    }
                    
                    Spacer()
                }
                .transition(.opacity)
            }
        }
        .onReceive(timer) { _ in
            if !gameStarted {
                // 3秒倒计时
                if gameCountdown > 0 {
                    gameCountdown -= 1
                } else if gameCountdown == 0 {
                    withAnimation {
                         gameStarted = true
                    }
                    gameCountdown = -1
                }
            } else if timeRemaining > 0 && !viewModel.isGameOver {
                timeRemaining -= 1
            } else if timeRemaining == 0 {
                // 游戏结束（时间耗尽）
                print("Game Over - Time's up!")
            }
        }
        .navigationTitle("配对挑战")
        .navigationBarBackButtonHidden(true)
    }
}
