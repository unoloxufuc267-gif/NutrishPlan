// MARK: - MainTabView.swift

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            AIPlanView()
                .tabItem {
                    Label("AI Plan", systemImage: "brain.head.profile")
                }
            
            LogView()
                .tabItem {
                    Label("Log", systemImage: "calendar")
                }
            
            HealthView()
                .tabItem {
                    Label("Health", systemImage: "heart.text.square.fill")
                }
        }
        .tint(Color.accentColor)
    }
}
