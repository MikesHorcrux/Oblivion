//
//  MainAppView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct MainAppView: View {
    var body: some View {
        Group {
            if isCompactDevice {
                // iPhone: Use tab bar navigation
                TabBarNavigationView()
            } else {
                // iPad, Mac, visionOS: Use sidebar navigation
                SidebarNavigationView()
            }
        }
    }
    
    private var isCompactDevice: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .phone
        #else
        return false
        #endif
    }
}
