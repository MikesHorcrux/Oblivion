//
//  AppRootView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct AppRootView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var userManager = UserManager.shared
    @State private var competitorManager = CompetitorManager.shared
    
    var body: some View {
        Group {
            if userManager.isOnboarded {
                MainAppView()
            } else {
                OnboardingFlowView()
            }
        }
        .animation(.easeInOut(duration: 0.5), value: userManager.isOnboarded)
        .onAppear {
            userManager.setModelContext(modelContext)
            competitorManager.setModelContext(modelContext)
        }
    }
}

#Preview {
    AppRootView()
}
