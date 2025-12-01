//
//  WordsPairing.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

struct WordsPairingView: View {
    var body: some View {
        // 使用一个 VStack 来承载游戏元素
        VStack {
            Text("Words Pairing Game")
                .font(.largeTitle)
                .bold()
                .padding(.bottom, 40)
            
            Text("Tap two cards to find a match!")
                .font(.title3)
            
            // 稍后我们将在这里放置游戏的配对卡片网格
            
            Spacer()
        }
        .padding(.top, 20)
        .navigationTitle("Words Pairing") // 游戏页面的导航栏标题
    }
}

#Preview {
    WordsPairingView()
}
