//
//  HomeView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/29/26.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Text("Empty State")
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button {
            } label: {
                Image(systemName: "plus")
                    .frame(width: Tokens.Size.addButton, height: Tokens.Size.addButton)
                    .font(.system(size: Tokens.Icon.addButtonSize, weight: Tokens.Icon.addButtonWeight))
                    .background(Color(.action), in: .circle)
                    .foregroundStyle(.white)
            }
            .padding()
            .accessibilityShowsLargeContentViewer {
                Label("Add task", systemImage: "plus")
            }
            .accessibilityLabel("Add task")
        }
    }
}


#Preview {
    HomeView()
}
