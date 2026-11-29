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
                    .font(.title.weight(.semibold))
                    .background(Color(.action), in: .circle)
                    .foregroundStyle(.white)
            }
            .padding()
            .accessibilityShowsLargeContentViewer()
            .accessibilityLabel("Add task")
        }
    }
}


#Preview {
    HomeView()
}
