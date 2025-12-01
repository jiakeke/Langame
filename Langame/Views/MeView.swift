//
//  MeView.swift
//  Langame
//
//  Created by Gary Jia on 2025/11/29.
//

import SwiftUI

struct MeView: View {
    var body: some View {
        NavigationView {
            Text("Welcome to Me!")
                .font(.largeTitle)
                .navigationTitle("Me")
        }
    }
}

#Preview {
    MeView()
}
