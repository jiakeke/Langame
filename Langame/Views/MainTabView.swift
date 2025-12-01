//
//  MainTabView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

// MARK: - 主视图 (TabBar Controller)

struct MainTabView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            
            // 1. Home 页面
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            // 2. Grammar 页面
            GrammarView()
                .tabItem {
                    Label("Grammar", systemImage: "text.book.closed.fill")
                }
                .tag(1)

            // 3. Vocabulary 页面
            VocabularyView()
                .tabItem {
                    Label("Vocabulary", systemImage: "abc")
                }
                .tag(2)

            // 4. Me 页面
            MeView()
                .tabItem {
                    Label("Me", systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(.gray) // 设置非选中状态的图标颜色为浅灰色
    }
}

#Preview {
    MainTabView()
}
