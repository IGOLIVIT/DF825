//
//  ContentView.swift
//  DF825
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameManager = GameManager()
    @State private var isLoading = true
    @State private var loadingProgress: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color("DeepNavyBlue")
                .ignoresSafeArea()
            
            if isLoading {
                LoadingView(progress: loadingProgress)
            } else if !gameManager.progress.hasCompletedOnboarding {
                OnboardingView(gameManager: gameManager)
                    .transition(.opacity)
            } else {
                MainTabView(gameManager: gameManager)
                    .transition(.opacity)
            }
        }
        .onAppear {
            startLoading()
        }
        .animation(.easeInOut(duration: 0.5), value: isLoading)
        .animation(.easeInOut(duration: 0.5), value: gameManager.progress.hasCompletedOnboarding)
    }
    
    private func startLoading() {
        // Animate loading progress
        withAnimation(.easeInOut(duration: 1.5)) {
            loadingProgress = 1.0
        }
        
        // Complete loading after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation {
                isLoading = false
            }
        }
    }
}

// MARK: - Loading View
struct LoadingView: View {
    let progress: CGFloat
    @State private var pulseAnimation = false
    @State private var particleOpacity: [Double] = Array(repeating: 0, count: 12)
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated sphere with particles
            ZStack {
                // Orbiting particles
                ForEach(0..<12, id: \.self) { index in
                    Circle()
                        .fill(Color("ElectricCyan"))
                        .frame(width: 6, height: 6)
                        .offset(y: -60)
                        .rotationEffect(.degrees(Double(index) * 30 + (pulseAnimation ? 360 : 0)))
                        .opacity(particleOpacity[index])
                }
                
                // Outer glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("ElectricCyan").opacity(0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 30,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .scaleEffect(pulseAnimation ? 1.1 : 0.9)
                
                // Main sphere
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white,
                                Color("ElectricCyan"),
                                Color("ElectricCyan").opacity(0.5)
                            ],
                            center: UnitPoint(x: 0.3, y: 0.3),
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: Color("ElectricCyan").opacity(0.5), radius: 20)
            }
            
            // Progress bar
            VStack(spacing: 16) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color("MutedBlue").opacity(0.5))
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [Color("ElectricCyan"), Color("ElectricCyan").opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * progress)
                    }
                }
                .frame(height: 6)
                .padding(.horizontal, 60)
                
                Text("Loading...")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SoftWhite").opacity(0.5))
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            // Start pulse animation
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
            
            // Animate particles appearing
            for i in 0..<12 {
                withAnimation(.easeOut(duration: 0.3).delay(Double(i) * 0.1)) {
                    particleOpacity[i] = 0.6
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
