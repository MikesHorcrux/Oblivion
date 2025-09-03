//
//  AppRootView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct AppRootView: View {
    @State private var userManager = UserManager.shared
    
    var body: some View {
        Group {
            if userManager.isOnboarded {
                MainAppView()
            } else {
                OnboardingFlowView()
            }
        }
        .animation(.easeInOut(duration: 0.5), value: userManager.isOnboarded)
    }
}

#Preview {
    AppRootView()
}
