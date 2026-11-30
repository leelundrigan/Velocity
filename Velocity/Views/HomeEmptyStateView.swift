//
//  HomeEmptyStateView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/29/26.
//

import SwiftUI

struct HomeEmptyStateView: View {
    var body: some View {
        VStack(alignment: .center) {
            Image(.emptyCurrent)
                .accessibilityHidden(true)

            Text("Let's get moving")
                .font(Tokens.Typography.emptyStateTitle)
                .foregroundStyle(.primary)

            Text("Add what's on your plate, then start the first thing you'll do.")
                .multilineTextAlignment(.center)
                .font(Tokens.Typography.emptyStateBody)
                .foregroundStyle(.secondary)
                .frame(maxWidth: Tokens.EmptyState.textMaxWidth)
        }
        .padding()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HomeEmptyStateView()
}
