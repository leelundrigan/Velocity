//
//  HomeView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/29/26.
//

import SwiftUI

struct HomeView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private var showsEmptyStateArrow: Bool {
        !dynamicTypeSize.isAccessibilitySize
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading) {
                Button {
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: Tokens.Icon.menuButtonSize, weight: Tokens.Icon.menuButtonWeight))
                        .foregroundStyle(Color(.action))
                        .frame(width: Tokens.Size.touchTarget, height: Tokens.Size.touchTarget)
                        .accessibilityLabel("Menu")
                }

                Text("Current")
                    .font(Tokens.Typography.screenTitle)
                    .foregroundStyle(.primary)
                Text("Week of Nov 22 – 28")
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
            .overlay(alignment: .topLeading) {
                if showsEmptyStateArrow {
                    Image(.emptyStateArrow)
                        .foregroundStyle(Color(.action))
                        // Move the artwork up/left so its tip lands just outside the circle's top-leading corner.
                        .offset(x: -(Tokens.EmptyState.arrowTip.x + Tokens.EmptyState.arrowGap),
                                y: -(Tokens.EmptyState.arrowTip.y + Tokens.EmptyState.arrowGap))
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .padding()
            .shadow(color: Color(.action).opacity(Tokens.Shadow.addButtonOpacity),
                    radius: Tokens.Shadow.addButtonRadius,
                    y: Tokens.Shadow.addButtonY)
            .accessibilityShowsLargeContentViewer {
                Label("Add task", systemImage: "plus")
            }
            .accessibilityLabel("Add task")
        }
        .background(Color(.appBackground))
    }
}


#Preview {
    HomeView()
}
