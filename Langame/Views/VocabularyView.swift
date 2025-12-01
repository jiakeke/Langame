//
//  VocabularyView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

import SwiftUI

struct VocabularyView: View {
    var body: some View {
        NavigationView {
            
            VStack {
                // 游戏列表标题
                Text("Available Vocabulary Games")
                    .font(.headline)
                    .padding(.top, 20)
                
                // --- 单词配对游戏图标和链接 ---
                NavigationLink(destination: WordsPairingSetupView()) { // <--- 链接到新的设置视图
                    VStack(spacing: 8) {
                        Image(systemName: "doc.on.doc.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.green)
                        
                        Text("Word Pairing Game")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .shadow(radius: 3)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Vocabulary")
        }
    }
}

#Preview {
    VocabularyView()
}
