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
            VStack(alignment: .leading) {
                Button {
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .foregroundStyle(Color(.action))
                }
                .padding(.bottom)

                Text("Current")
                    .font(Tokens.Typography.screenTitle)
                    .foregroundStyle(.primary)
                Text("Week of Nov 22 - 28")
                    .font(Tokens.Typography.screenSubtitle)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .overlay {
                HomeEmptyStateView()
            }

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
            .overlay(alignment: .bottomTrailing) {
                Image(.emptyStateArrow)
                    .foregroundStyle(Color(.action))
                    .offset(x: -55, y: -50) // negative values move up & left
                    .allowsHitTesting(false)
            }
        }
    }
}


#Preview {
    HomeView()
}
