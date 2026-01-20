//
//  GameManager.swift
//  DF825
//

import Foundation
import SwiftUI
import Combine

class GameManager: ObservableObject {
    @Published var progress: PlayerProgress
    @Published var selectedDifficulty: Difficulty = .easy
    @Published var currentLevel: Int = 1
    
    private let saveKey = "GravityTraceProgress"
    
    init() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = PlayerProgress()
        }
    }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    func completeOnboarding() {
        progress.hasCompletedOnboarding = true
        save()
    }
    
    func completeLevel(result: GameResult) {
        guard currentLevel >= 1 && currentLevel <= 10 else { return }
        
        var level = progress.levels(for: selectedDifficulty)[currentLevel - 1]
        
        // Always update best accuracy if better
        if result.accuracy > level.bestAccuracy {
            level.bestAccuracy = result.accuracy
        }
        
        // Only add rewards on first completion
        if !level.isCompleted && result.isSuccess {
            level.isCompleted = true
            level.flowPointsEarned = result.flowPointsEarned
            progress.totalFlowPoints += result.flowPointsEarned
            progress.totalEnergyShards += result.energyShardsEarned
            progress.totalStabilityMarks += result.stabilityMarksEarned
        }
        
        progress.updateLevel(level)
        
        // Check for unlocks
        checkUnlocks()
        
        save()
    }
    
    private func checkUnlocks() {
        // Unlock board styles based on progress
        if progress.totalFlowPoints >= 100 && !progress.unlockedBoardStyles.contains("neon") {
            progress.unlockedBoardStyles.append("neon")
        }
        if progress.totalFlowPoints >= 250 && !progress.unlockedBoardStyles.contains("cosmic") {
            progress.unlockedBoardStyles.append("cosmic")
        }
        if progress.totalFlowPoints >= 500 && !progress.unlockedBoardStyles.contains("aurora") {
            progress.unlockedBoardStyles.append("aurora")
        }
        
        // Unlock visual effects
        if progress.totalEnergyShards >= 20 && !progress.unlockedVisualEffects.contains("trail") {
            progress.unlockedVisualEffects.append("trail")
        }
        if progress.totalStabilityMarks >= 15 && !progress.unlockedVisualEffects.contains("pulse") {
            progress.unlockedVisualEffects.append("pulse")
        }
    }
    
    func resetProgress() {
        progress = PlayerProgress()
        save()
    }
    
    func nextAvailableLevel(for difficulty: Difficulty) -> Int {
        let levels = progress.levels(for: difficulty)
        for (index, level) in levels.enumerated() {
            if !level.isCompleted {
                return index + 1
            }
        }
        return 10
    }
    
    func isLevelUnlocked(_ levelNumber: Int, difficulty: Difficulty) -> Bool {
        if levelNumber == 1 { return true }
        let levels = progress.levels(for: difficulty)
        return levels[levelNumber - 2].isCompleted
    }
}

