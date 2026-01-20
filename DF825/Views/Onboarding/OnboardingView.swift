//
//  OnboardingView.swift
//  DF825
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameManager: GameManager
    @State private var currentPage = 0
    @State private var isTransitioning = false
    
    var body: some View {
        ZStack {
            Color("DeepNavyBlue")
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                OnboardingPage1()
                    .tag(0)
                
                OnboardingPage2()
                    .tag(1)
                
                OnboardingPage3(onComplete: completeOnboarding)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.4), value: currentPage)
            
            VStack {
                Spacer()
                
                // Page indicators
                HStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color("ElectricCyan") : Color("MutedBlue"))
                            .frame(width: currentPage == index ? 10 : 8, height: currentPage == index ? 10 : 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 20)
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                currentPage -= 1
                            }
                        }) {
                            Text("Back")
                                .font(.system(size: 17, weight: .medium, design: .rounded))
                                .foregroundColor(Color("SoftWhite").opacity(0.7))
                                .frame(width: 100, height: 50)
                        }
                    } else {
                        Spacer()
                            .frame(width: 100)
                    }
                    
                    Spacer()
                    
                    if currentPage < 2 {
                        Button(action: {
                            withAnimation {
                                currentPage += 1
                            }
                        }) {
                            HStack(spacing: 8) {
                                Text("Next")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(Color("DeepNavyBlue"))
                            .frame(width: 120, height: 50)
                            .background(Color("ElectricCyan"))
                            .clipShape(Capsule())
                        }
                    } else {
                        Button(action: completeOnboarding) {
                            HStack(spacing: 8) {
                                Text("Begin")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                Image(systemName: "sparkles")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(Color("DeepNavyBlue"))
                            .frame(width: 120, height: 50)
                            .background(Color("WarmGoldAccent"))
                            .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.5)) {
            isTransitioning = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            gameManager.completeOnboarding()
        }
    }
}

// MARK: - Onboarding Page 1
struct OnboardingPage1: View {
    @State private var animateParticles = false
    @State private var particles: [ParticleData] = []
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Animated particle field
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color("ElectricCyan"),
                                    Color("ElectricCyan").opacity(0.3)
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: particle.size
                            )
                        )
                        .frame(width: particle.size, height: particle.size)
                        .offset(x: particle.x, y: animateParticles ? particle.endY : particle.startY)
                        .opacity(animateParticles ? particle.opacity : 0)
                        .blur(radius: particle.blur)
                }
            }
            .frame(height: 350)
            
            Spacer()
            
            // Text content
            VStack(spacing: 16) {
                Text("Every path reacts to your timing.")
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SoftWhite"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            generateParticles()
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: false)) {
                animateParticles = true
            }
        }
    }
    
    private func generateParticles() {
        particles = (0..<25).map { _ in
            ParticleData(
                x: CGFloat.random(in: -150...150),
                startY: -200,
                endY: CGFloat.random(in: 100...300),
                size: CGFloat.random(in: 6...18),
                opacity: Double.random(in: 0.4...1.0),
                blur: CGFloat.random(in: 0...2)
            )
        }
    }
}

// MARK: - Onboarding Page 2
struct OnboardingPage2: View {
    @State private var animateShift = false
    @State private var pathOffsets: [CGFloat] = [-20, 10, -15, 20, -10, 15, -5, 25]
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Animated shifting paths
            ZStack {
                ForEach(0..<8, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color("ElectricCyan").opacity(0.3),
                                    Color("ElectricCyan").opacity(0.7),
                                    Color("ElectricCyan").opacity(0.3)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 3, height: 60)
                        .offset(
                            x: animateShift ? pathOffsets[index] : -pathOffsets[index],
                            y: CGFloat(index) * 40 - 140
                        )
                        .animation(
                            .easeInOut(duration: 1.5 + Double(index) * 0.1)
                            .repeatForever(autoreverses: true),
                            value: animateShift
                        )
                }
                
                // Glowing center orb
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("WarmGoldAccent"),
                                Color("WarmGoldAccent").opacity(0.5),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 5,
                            endRadius: 30
                        )
                    )
                    .frame(width: 60, height: 60)
                    .offset(y: animateShift ? 20 : -20)
                    .animation(
                        .easeInOut(duration: 2)
                        .repeatForever(autoreverses: true),
                        value: animateShift
                    )
            }
            .frame(height: 350)
            
            Spacer()
            
            // Text content
            VStack(spacing: 16) {
                Text("Control motion, not chance.")
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SoftWhite"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            animateShift = true
        }
    }
}

// MARK: - Onboarding Page 3
struct OnboardingPage3: View {
    let onComplete: () -> Void
    @State private var sphereProgress: CGFloat = 0
    @State private var targetGlow = false
    @State private var showSuccess = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Animated sphere reaching target
            ZStack {
                // Path trail
                ForEach(0..<5, id: \.self) { index in
                    Circle()
                        .fill(Color("ElectricCyan").opacity(0.2 - Double(index) * 0.04))
                        .frame(width: 20 - CGFloat(index) * 2, height: 20 - CGFloat(index) * 2)
                        .offset(y: -200 + sphereProgress * 350 - CGFloat(index) * 25)
                        .opacity(sphereProgress > 0.1 ? 1 : 0)
                }
                
                // Target zone
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color("WarmGoldAccent").opacity(targetGlow ? 0.4 : 0.2))
                        .frame(width: 100, height: 30)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color("WarmGoldAccent"), lineWidth: 2)
                        .frame(width: 100, height: 30)
                }
                .offset(y: 150)
                .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: targetGlow)
                
                // Energy sphere
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.white,
                                    Color("ElectricCyan"),
                                    Color("ElectricCyan").opacity(0.5)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 15
                            )
                        )
                        .frame(width: 24, height: 24)
                    
                    if showSuccess {
                        Circle()
                            .stroke(Color("WarmGoldAccent"), lineWidth: 3)
                            .frame(width: 40, height: 40)
                            .scaleEffect(showSuccess ? 1.5 : 1)
                            .opacity(showSuccess ? 0 : 1)
                    }
                }
                .offset(y: -200 + sphereProgress * 350)
            }
            .frame(height: 350)
            
            Spacer()
            
            // Text content
            VStack(spacing: 16) {
                Text("Start shaping the outcome.")
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SoftWhite"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            targetGlow = true
            
            withAnimation(.easeIn(duration: 2.0).delay(0.5)) {
                sphereProgress = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    showSuccess = true
                }
            }
        }
    }
}

// MARK: - Particle Data
struct ParticleData: Identifiable {
    let id = UUID()
    let x: CGFloat
    let startY: CGFloat
    let endY: CGFloat
    let size: CGFloat
    let opacity: Double
    let blur: CGFloat
}

#Preview {
    OnboardingView(gameManager: GameManager())
}

