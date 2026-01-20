//
//  PlayView.swift
//  DF825
//

import SwiftUI

struct PlayView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showGame = false
    @State private var buttonScale: [Bool] = [false, false, false]
    @State private var previewAnimation = false
    
    var body: some View {
        ZStack {
            Color("DeepNavyBlue")
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Select Challenge")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        Text("Choose your difficulty and begin")
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(Color("SoftWhite").opacity(0.6))
                    }
                    .padding(.top, 60)
                    
                    // Board Preview
                    BoardPreviewView(difficulty: gameManager.selectedDifficulty, animate: previewAnimation)
                        .frame(height: 200)
                        .padding(.horizontal, 24)
                    
                    // Difficulty Selector
                    VStack(spacing: 12) {
                        ForEach(Array(Difficulty.allCases.enumerated()), id: \.element) { index, difficulty in
                            DifficultyButton(
                                difficulty: difficulty,
                                isSelected: gameManager.selectedDifficulty == difficulty,
                                completedLevels: gameManager.progress.completedCount(for: difficulty),
                                isPressed: buttonScale[index]
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    buttonScale[index] = true
                                    gameManager.selectedDifficulty = difficulty
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    buttonScale[index] = false
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Mode Description
                    VStack(spacing: 12) {
                        Text(gameManager.selectedDifficulty.description)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(Color("SoftWhite").opacity(0.7))
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color("MutedBlue").opacity(0.5))
                    )
                    .padding(.horizontal, 24)
                    
                    // Start Game Button
                    Button(action: {
                        gameManager.currentLevel = gameManager.nextAvailableLevel(for: gameManager.selectedDifficulty)
                        showGame = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 20, weight: .semibold))
                            
                            Text("Start Level \(gameManager.nextAvailableLevel(for: gameManager.selectedDifficulty))")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(Color("DeepNavyBlue"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [Color("ElectricCyan"), Color("ElectricCyan").opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: Color("ElectricCyan").opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    
                    // Level Selector
                    LevelSelectorView(gameManager: gameManager, showGame: $showGame)
                        .padding(.horizontal, 24)
                    
                    Spacer()
                        .frame(height: 120)
                }
            }
        }
        .onAppear {
            previewAnimation = true
        }
        .fullScreenCover(isPresented: $showGame) {
            GameView(gameManager: gameManager, isPresented: $showGame)
        }
    }
}

// MARK: - Board Preview
struct BoardPreviewView: View {
    let difficulty: Difficulty
    let animate: Bool
    
    @State private var sphereY: CGFloat = -80
    @State private var animationId = UUID()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("MutedBlue").opacity(0.6),
                                Color("DeepNavyBlue")
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color("ElectricCyan").opacity(0.3), lineWidth: 1)
                    )
                
                // Obstacles
                ForEach(0..<difficulty.obstacleCount, id: \.self) { index in
                    let row = index / 4
                    let col = index % 4
                    let xOffset = CGFloat(col - 1) * 50 + (row % 2 == 0 ? 25 : 0) - 25
                    let yOffset = CGFloat(row) * 35 - 40
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("ElectricCyan").opacity(0.8), Color("ElectricCyan").opacity(0.3)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 8
                            )
                        )
                        .frame(width: 12, height: 12)
                        .offset(x: xOffset, y: yOffset)
                        .opacity(animate ? 1 : 0)
                        .animation(.easeOut(duration: 0.3).delay(Double(index) * 0.03), value: animate)
                }
                
                // Target zones
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(index == 2 ? Color("WarmGoldAccent").opacity(0.6) : Color("ElectricCyan").opacity(0.3))
                            .frame(width: difficulty.targetZoneWidth / 3, height: 16)
                    }
                }
                .offset(y: 75)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 0.4).delay(0.3), value: animate)
                
                // Animated sphere
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white, Color("ElectricCyan")],
                            center: .center,
                            startRadius: 0,
                            endRadius: 8
                        )
                    )
                    .frame(width: 16, height: 16)
                    .offset(y: sphereY)
                    .opacity(animate ? 1 : 0)
                    .id(animationId)
            }
        }
        .onAppear {
            startSphereAnimation()
        }
        .onChange(of: animate) { newValue in
            if newValue {
                startSphereAnimation()
            }
        }
        .onChange(of: difficulty) { _ in
            // Reset and restart animation when difficulty changes
            sphereY = -80
            animationId = UUID()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                startSphereAnimation()
            }
        }
    }
    
    private func startSphereAnimation() {
        guard animate else { return }
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            sphereY = 50
        }
    }
}

// MARK: - Difficulty Button
struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let completedLevels: Int
    let isPressed: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.rawValue)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(isSelected ? Color("DeepNavyBlue") : Color("SoftWhite"))
                    
                    Text("\(completedLevels)/10 completed")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(isSelected ? Color("DeepNavyBlue").opacity(0.7) : Color("SoftWhite").opacity(0.5))
                }
                
                Spacer()
                
                // Progress indicator
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color("DeepNavyBlue").opacity(0.3) : Color("SoftWhite").opacity(0.2), lineWidth: 3)
                        .frame(width: 44, height: 44)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(completedLevels) / 10.0)
                        .stroke(
                            isSelected ? Color("DeepNavyBlue") : Color("ElectricCyan"),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 44, height: 44)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(completedLevels * 10)%")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(isSelected ? Color("DeepNavyBlue") : Color("SoftWhite"))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color("ElectricCyan") : Color("MutedBlue").opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? Color.clear : Color("ElectricCyan").opacity(0.3),
                                lineWidth: 1
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Level Selector
struct LevelSelectorView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var showGame: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("All Levels")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(Color("SoftWhite"))
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                ForEach(1...10, id: \.self) { level in
                    LevelButton(
                        level: level,
                        isCompleted: gameManager.progress.levels(for: gameManager.selectedDifficulty)[level - 1].isCompleted,
                        isUnlocked: gameManager.isLevelUnlocked(level, difficulty: gameManager.selectedDifficulty),
                        accuracy: gameManager.progress.levels(for: gameManager.selectedDifficulty)[level - 1].bestAccuracy
                    ) {
                        gameManager.currentLevel = level
                        showGame = true
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color("MutedBlue").opacity(0.4))
        )
    }
}

// MARK: - Level Button
struct LevelButton: View {
    let level: Int
    let isCompleted: Bool
    let isUnlocked: Bool
    let accuracy: Double
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            if isUnlocked {
                action()
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isCompleted ? Color("ElectricCyan").opacity(0.8) :
                        isUnlocked ? Color("MutedBlue") : Color("MutedBlue").opacity(0.3)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isCompleted ? Color("ElectricCyan") : Color.clear,
                                lineWidth: 2
                            )
                    )
                
                if isUnlocked {
                    VStack(spacing: 2) {
                        Text("\(level)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(isCompleted ? Color("DeepNavyBlue") : Color("SoftWhite"))
                        
                        if isCompleted {
                            Text("\(Int(accuracy))%")
                                .font(.system(size: 9, weight: .medium, design: .rounded))
                                .foregroundColor(Color("DeepNavyBlue").opacity(0.7))
                        }
                    }
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color("SoftWhite").opacity(0.3))
                }
            }
            .frame(height: 56)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isUnlocked)
    }
}

#Preview {
    PlayView(gameManager: GameManager())
}

