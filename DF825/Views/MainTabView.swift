//
//  MainTabView.swift
//  DF825
//

import SwiftUI

struct MainTabView: View {
    @ObservedObject var gameManager: GameManager
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content - using ZStack instead of TabView to avoid swipe conflicts
            Group {
                switch selectedTab {
                case 0:
                    PlayView(gameManager: gameManager)
                case 1:
                    ProgressView(gameManager: gameManager)
                case 2:
                    SettingsView(gameManager: gameManager)
                default:
                    PlayView(gameManager: gameManager)
                }
            }
            
            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    @State private var tabAnimations: [Bool] = [false, false, false]
    
    private let tabs: [(icon: String, label: String)] = [
        ("play.fill", "Play"),
        ("chart.bar.fill", "Progress"),
        ("gearshape.fill", "Settings")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { index in
                TabBarButton(
                    icon: tabs[index].icon,
                    label: tabs[index].label,
                    isSelected: selectedTab == index,
                    isAnimating: tabAnimations[index]
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                        tabAnimations[index] = true
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        tabAnimations[index] = false
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .background(
            Rectangle()
                .fill(Color("MutedBlue").opacity(0.95))
                .overlay(
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color("ElectricCyan").opacity(0.1), Color.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 1),
                    alignment: .top
                )
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Tab Bar Button
struct TabBarButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let isAnimating: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(isSelected ? Color("ElectricCyan") : Color("SoftWhite").opacity(0.5))
                    .scaleEffect(isAnimating ? 1.2 : 1.0)
                
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? Color("ElectricCyan") : Color("SoftWhite").opacity(0.5))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MainTabView(gameManager: GameManager())
}

