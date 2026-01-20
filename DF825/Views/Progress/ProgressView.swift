//
//  ProgressView.swift
//  DF825
//

import SwiftUI

struct ProgressView: View {
    @ObservedObject var gameManager: GameManager
    @State private var animateProgress = false
    
    var body: some View {
        ZStack {
            Color("DeepNavyBlue")
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    Text("Your Progress")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color("SoftWhite"))
                        .padding(.top, 60)
                    
                    // Main stats cards
                    HStack(spacing: 16) {
                        MainStatCard(
                            icon: "checkmark.circle.fill",
                            value: "\(gameManager.progress.totalCompletedLevels)",
                            label: "Levels Done",
                            color: Color("ElectricCyan"),
                            animate: animateProgress
                        )
                        
                        MainStatCard(
                            icon: "target",
                            value: "\(Int(gameManager.progress.overallAccuracy))%",
                            label: "Accuracy",
                            color: Color("WarmGoldAccent"),
                            animate: animateProgress
                        )
                    }
                    .padding(.horizontal, 24)
                    
                    // Rewards section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Collected Rewards")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        HStack(spacing: 12) {
                            RewardCard(
                                icon: "bolt.fill",
                                value: gameManager.progress.totalFlowPoints,
                                label: "Flow Points",
                                color: Color("ElectricCyan")
                            )
                            
                            RewardCard(
                                icon: "diamond.fill",
                                value: gameManager.progress.totalEnergyShards,
                                label: "Energy Shards",
                                color: Color("WarmGoldAccent")
                            )
                            
                            RewardCard(
                                icon: "shield.fill",
                                value: gameManager.progress.totalStabilityMarks,
                                label: "Stability Marks",
                                color: Color("ElectricCyan")
                            )
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("MutedBlue").opacity(0.4))
                    )
                    .padding(.horizontal, 24)
                    
                    // Difficulty progress
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Challenge Progress")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            DifficultyProgressCard(
                                difficulty: difficulty,
                                progress: gameManager.progress,
                                animate: animateProgress
                            )
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("MutedBlue").opacity(0.4))
                    )
                    .padding(.horizontal, 24)
                    
                    // Unlocks section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Unlocked Rewards")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        // Board styles
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Board Styles")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Color("SoftWhite").opacity(0.6))
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(allBoardStyles, id: \.name) { style in
                                        UnlockableItemView(
                                            name: style.name,
                                            icon: style.icon,
                                            isUnlocked: gameManager.progress.unlockedBoardStyles.contains(style.id),
                                            requirement: style.requirement
                                        )
                                    }
                                }
                            }
                        }
                        
                        // Visual effects
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Visual Effects")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Color("SoftWhite").opacity(0.6))
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(allVisualEffects, id: \.name) { effect in
                                        UnlockableItemView(
                                            name: effect.name,
                                            icon: effect.icon,
                                            isUnlocked: gameManager.progress.unlockedVisualEffects.contains(effect.id),
                                            requirement: effect.requirement
                                        )
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("MutedBlue").opacity(0.4))
                    )
                    .padding(.horizontal, 24)
                    
                    Spacer()
                        .frame(height: 120)
                }
            }
        }
        .onAppear {
            // Reset animation state first
            animateProgress = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.8)) {
                    animateProgress = true
                }
            }
        }
        .onDisappear {
            animateProgress = false
        }
    }
    
    // Unlockable items data
    private var allBoardStyles: [(id: String, name: String, icon: String, requirement: String)] {
        [
            ("default", "Classic", "square.grid.3x3", "Default"),
            ("neon", "Neon", "sparkle", "100 Flow Points"),
            ("cosmic", "Cosmic", "moon.stars", "250 Flow Points"),
            ("aurora", "Aurora", "rainbow", "500 Flow Points")
        ]
    }
    
    private var allVisualEffects: [(id: String, name: String, icon: String, requirement: String)] {
        [
            ("glow", "Glow", "sun.max.fill", "Default"),
            ("trail", "Trail", "wind", "20 Energy Shards"),
            ("pulse", "Pulse", "waveform.circle", "15 Stability Marks")
        ]
    }
}

// MARK: - Main Stat Card
struct MainStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    let animate: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
            }
            
            Text(value)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color("SoftWhite"))
            
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color("SoftWhite").opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color("MutedBlue").opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
        .scaleEffect(animate ? 1 : 0.9)
        .opacity(animate ? 1 : 0)
    }
}

// MARK: - Reward Card
struct RewardCard: View {
    let icon: String
    let value: Int
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text("\(value)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(Color("SoftWhite"))
            
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color("SoftWhite").opacity(0.5))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("DeepNavyBlue").opacity(0.5))
        )
    }
}

// MARK: - Difficulty Progress Card
struct DifficultyProgressCard: View {
    let difficulty: Difficulty
    let progress: PlayerProgress
    let animate: Bool
    
    private var completedCount: Int {
        progress.completedCount(for: difficulty)
    }
    
    private var progressPercentage: Double {
        progress.progressPercentage(for: difficulty)
    }
    
    private var averageAccuracy: Double {
        let levels = progress.levels(for: difficulty)
        let completed = levels.filter { $0.isCompleted }
        guard !completed.isEmpty else { return 0 }
        return completed.reduce(0.0) { $0 + $1.bestAccuracy } / Double(completed.count)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(difficulty.rawValue)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SoftWhite"))
                
                Spacer()
                
                Text("\(completedCount)/10")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color("ElectricCyan"))
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color("DeepNavyBlue").opacity(0.5))
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color("ElectricCyan"), Color("ElectricCyan").opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: animate ? geometry.size.width * progressPercentage : 0)
                }
            }
            .frame(height: 12)
            
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "target")
                        .font(.system(size: 12))
                    Text("Avg: \(Int(averageAccuracy))%")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundColor(Color("SoftWhite").opacity(0.5))
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 12))
                    Text("\(progress.levels(for: difficulty).reduce(0) { $0 + $1.flowPointsEarned })")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundColor(Color("WarmGoldAccent").opacity(0.7))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("DeepNavyBlue").opacity(0.4))
        )
    }
}

// MARK: - Unlockable Item View
struct UnlockableItemView: View {
    let name: String
    let icon: String
    let isUnlocked: Bool
    let requirement: String
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(isUnlocked ? Color("ElectricCyan").opacity(0.2) : Color("DeepNavyBlue").opacity(0.5))
                    .frame(width: 60, height: 60)
                
                if isUnlocked {
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(Color("ElectricCyan"))
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color("SoftWhite").opacity(0.3))
                }
            }
            
            Text(name)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(isUnlocked ? Color("SoftWhite") : Color("SoftWhite").opacity(0.5))
            
            if !isUnlocked {
                Text(requirement)
                    .font(.system(size: 9, weight: .regular, design: .rounded))
                    .foregroundColor(Color("SoftWhite").opacity(0.3))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .frame(width: 80)
    }
}

#Preview {
    ProgressView(gameManager: GameManager())
}

