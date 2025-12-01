//
//  HomeView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationView {
            Text("Welcome to Home")
                .font(.largeTitle)
                .navigationTitle("Home")
        }
    }
}

#Preview {
    HomeView()
}
