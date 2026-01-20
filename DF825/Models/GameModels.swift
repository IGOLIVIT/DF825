//
//  GameModels.swift
//  DF825
//

import Foundation
import SwiftUI

// MARK: - Difficulty Enum
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var obstacleCount: Int {
        switch self {
        case .easy: return 8
        case .normal: return 12
        case .hard: return 16
        }
    }
    
    var speedMultiplier: CGFloat {
        switch self {
        case .easy: return 0.7
        case .normal: return 1.0
        case .hard: return 1.4
        }
    }
    
    var description: String {
        switch self {
        case .easy: return "Fewer obstacles, slower motion. Perfect for learning the flow."
        case .normal: return "Balanced challenge. Precision meets timing."
        case .hard: return "Tight paths, fast physics. For those who seek mastery."
        }
    }
    
    var targetZoneWidth: CGFloat {
        switch self {
        case .easy: return 80
        case .normal: return 60
        case .hard: return 45
        }
    }
    
    var nudgeCount: Int {
        switch self {
        case .easy: return 5
        case .normal: return 3
        case .hard: return 2
        }
    }
}

// MARK: - Level Model
struct GameLevel: Identifiable, Codable {
    let id: Int
    let difficulty: Difficulty
    var isCompleted: Bool
    var bestAccuracy: Double
    var flowPointsEarned: Int
    
    init(id: Int, difficulty: Difficulty) {
        self.id = id
        self.difficulty = difficulty
        self.isCompleted = false
        self.bestAccuracy = 0
        self.flowPointsEarned = 0
    }
}

// MARK: - Player Progress
struct PlayerProgress: Codable {
    var totalFlowPoints: Int
    var totalEnergyShards: Int
    var totalStabilityMarks: Int
    var easyLevels: [GameLevel]
    var normalLevels: [GameLevel]
    var hardLevels: [GameLevel]
    var hasCompletedOnboarding: Bool
    var unlockedBoardStyles: [String]
    var unlockedVisualEffects: [String]
    
    init() {
        self.totalFlowPoints = 0
        self.totalEnergyShards = 0
        self.totalStabilityMarks = 0
        self.easyLevels = (1...10).map { GameLevel(id: $0, difficulty: .easy) }
        self.normalLevels = (1...10).map { GameLevel(id: $0, difficulty: .normal) }
        self.hardLevels = (1...10).map { GameLevel(id: $0, difficulty: .hard) }
        self.hasCompletedOnboarding = false
        self.unlockedBoardStyles = ["default"]
        self.unlockedVisualEffects = ["glow"]
    }
    
    func levels(for difficulty: Difficulty) -> [GameLevel] {
        switch difficulty {
        case .easy: return easyLevels
        case .normal: return normalLevels
        case .hard: return hardLevels
        }
    }
    
    mutating func updateLevel(_ level: GameLevel) {
        switch level.difficulty {
        case .easy:
            if let index = easyLevels.firstIndex(where: { $0.id == level.id }) {
                easyLevels[index] = level
            }
        case .normal:
            if let index = normalLevels.firstIndex(where: { $0.id == level.id }) {
                normalLevels[index] = level
            }
        case .hard:
            if let index = hardLevels.firstIndex(where: { $0.id == level.id }) {
                hardLevels[index] = level
            }
        }
    }
    
    var totalCompletedLevels: Int {
        let easyCompleted = easyLevels.filter { $0.isCompleted }.count
        let normalCompleted = normalLevels.filter { $0.isCompleted }.count
        let hardCompleted = hardLevels.filter { $0.isCompleted }.count
        return easyCompleted + normalCompleted + hardCompleted
    }
    
    var overallAccuracy: Double {
        let allLevels = easyLevels + normalLevels + hardLevels
        let completedLevels = allLevels.filter { $0.isCompleted }
        guard !completedLevels.isEmpty else { return 0 }
        let totalAccuracy = completedLevels.reduce(0.0) { $0 + $1.bestAccuracy }
        return totalAccuracy / Double(completedLevels.count)
    }
    
    func completedCount(for difficulty: Difficulty) -> Int {
        levels(for: difficulty).filter { $0.isCompleted }.count
    }
    
    func progressPercentage(for difficulty: Difficulty) -> Double {
        Double(completedCount(for: difficulty)) / 10.0
    }
}

// MARK: - Obstacle Model
struct Obstacle: Identifiable {
    let id = UUID()
    var position: CGPoint
    let size: CGFloat
    let isDeflector: Bool
    
    init(position: CGPoint, size: CGFloat = 20, isDeflector: Bool = true) {
        self.position = position
        self.size = size
        self.isDeflector = isDeflector
    }
}

// MARK: - Target Zone Model
struct TargetZone: Identifiable {
    let id = UUID()
    let position: CGPoint
    let width: CGFloat
    let pointMultiplier: Double
    let isGolden: Bool
    
    init(position: CGPoint, width: CGFloat, pointMultiplier: Double = 1.0, isGolden: Bool = false) {
        self.position = position
        self.width = width
        self.pointMultiplier = pointMultiplier
        self.isGolden = isGolden
    }
}

// MARK: - Energy Sphere Model
struct EnergySphere {
    var position: CGPoint
    var velocity: CGVector
    let radius: CGFloat = 12
    
    init(startPosition: CGPoint) {
        self.position = startPosition
        self.velocity = CGVector(dx: 0, dy: 0)
    }
    
    mutating func applyGravity(multiplier: CGFloat) {
        velocity.dy += 0.3 * multiplier
    }
    
    mutating func applyNudge(direction: CGFloat) {
        velocity.dx += direction * 2.5
    }
    
    mutating func updatePosition() {
        // Clamp velocity to prevent physics instability
        let maxVelocity: CGFloat = 20.0
        velocity.dx = max(-maxVelocity, min(maxVelocity, velocity.dx))
        velocity.dy = max(-maxVelocity, min(maxVelocity, velocity.dy))
        
        position.x += velocity.dx
        position.y += velocity.dy
        
        // Apply slight friction
        velocity.dx *= 0.995
    }
    
    mutating func bounce(normal: CGVector, dampening: CGFloat = 0.7) {
        let dotProduct = velocity.dx * normal.dx + velocity.dy * normal.dy
        velocity.dx -= 2 * dotProduct * normal.dx
        velocity.dy -= 2 * dotProduct * normal.dy
        velocity.dx *= dampening
        velocity.dy *= dampening
    }
}

// MARK: - Game State
enum GameState: Equatable {
    case ready
    case releasing
    case inProgress
    case landed
    case completed
}

// MARK: - Game Result
struct GameResult {
    let accuracy: Double
    let flowPointsEarned: Int
    let energyShardsEarned: Int
    let stabilityMarksEarned: Int
    let landedInGoldenZone: Bool
    
    var isSuccess: Bool {
        accuracy >= 50
    }
}

