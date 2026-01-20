//
//  GameEngine.swift
//  DF825
//

import Foundation
import SwiftUI
import Combine

@MainActor
class GameEngine: ObservableObject {
    @Published var sphere: EnergySphere
    @Published var obstacles: [Obstacle] = []
    @Published var targetZones: [TargetZone] = []
    @Published var gameState: GameState = .ready
    @Published var nudgesRemaining: Int = 3
    @Published var releasePosition: CGFloat?
    @Published var hitObstacles: Set<UUID> = []
    @Published var landedZone: TargetZone?
    
    private var displayLink: CADisplayLink?
    private var boardSize: CGSize = .zero
    private var currentDifficulty: Difficulty = .easy
    private var currentLevel: Int = 1
    private var totalBounces: Int = 0
    private var maxAccuracyDistance: CGFloat = 0
    private var randomGenerator: RandomNumberGeneratorWithSeed
    
    init() {
        self.randomGenerator = RandomNumberGeneratorWithSeed(seed: 0)
        self.sphere = EnergySphere(startPosition: CGPoint(x: 200, y: 50))
    }
    
    nonisolated deinit {
        // Note: displayLink cleanup is handled in stopGameLoop
        // which is called when gameState changes
    }
    
    func setBoardSize(_ size: CGSize) {
        guard size.width > 0 && size.height > 0 else { return }
        boardSize = size
        if obstacles.isEmpty {
            generateObstacles()
            generateTargetZones()
        }
    }
    
    func resetGame(difficulty: Difficulty, level: Int) {
        currentDifficulty = difficulty
        currentLevel = level
        nudgesRemaining = difficulty.nudgeCount
        gameState = .ready
        releasePosition = nil
        hitObstacles.removeAll()
        landedZone = nil
        totalBounces = 0
        
        // Reset random generator with deterministic seed
        randomGenerator = RandomNumberGeneratorWithSeed(seed: UInt64(level * 100 + difficulty.hashValue))
        
        let startX = boardSize.width > 0 ? boardSize.width / 2 : 200
        sphere = EnergySphere(startPosition: CGPoint(x: startX, y: 50))
        
        generateObstacles()
        generateTargetZones()
        
        stopGameLoop()
    }
    
    private func generateObstacles() {
        obstacles.removeAll()
        
        guard boardSize.width > 0 && boardSize.height > 0 else { return }
        
        let rows = currentDifficulty.obstacleCount / 4 + 1
        let horizontalSpacing = max((boardSize.width - 80) / 4, 40)
        let verticalSpacing = max((boardSize.height - 150) / CGFloat(rows + 1), 30)
        
        for row in 0..<rows {
            let colCount = row % 2 == 0 ? 4 : 3
            let offsetX = row % 2 == 0 ? 0 : horizontalSpacing / 2
            
            for col in 0..<colCount {
                let baseX = 50 + CGFloat(col) * horizontalSpacing + offsetX
                let baseY = 80 + CGFloat(row) * verticalSpacing
                
                // Add slight variation based on level using thread-safe random
                let variationX = CGFloat(randomGenerator.nextDouble() - 0.5) * 20 * (CGFloat(currentLevel) / 10)
                let variationY = CGFloat(randomGenerator.nextDouble() - 0.5) * 10
                
                let position = CGPoint(
                    x: max(30, min(boardSize.width - 30, baseX + variationX)),
                    y: max(60, min(boardSize.height - 100, baseY + variationY))
                )
                
                let size: CGFloat = currentDifficulty == .hard ? 16 : (currentDifficulty == .normal ? 18 : 20)
                
                obstacles.append(Obstacle(position: position, size: size))
            }
        }
    }
    
    private func generateTargetZones() {
        targetZones.removeAll()
        
        guard boardSize.width > 0 && boardSize.height > 0 else { return }
        
        let zoneCount = 5
        let totalWidth = boardSize.width - 40
        let zoneWidth = max(totalWidth / CGFloat(zoneCount) - 4, 20)
        
        for i in 0..<zoneCount {
            let x = 20 + CGFloat(i) * (zoneWidth + 4) + zoneWidth / 2
            let isGolden = i == zoneCount / 2
            let multiplier = isGolden ? 2.0 : (i == 1 || i == 3 ? 1.5 : 1.0)
            
            targetZones.append(TargetZone(
                position: CGPoint(x: x, y: boardSize.height - 40),
                width: zoneWidth,
                pointMultiplier: multiplier,
                isGolden: isGolden
            ))
        }
        
        // Calculate max accuracy distance (edge to center)
        maxAccuracyDistance = max(boardSize.width / 2, 1)
    }
    
    func setReleasePosition(_ x: CGFloat) {
        releasePosition = x
        sphere.position.x = x
        sphere.position.y = 50
        
        if gameState == .ready {
            gameState = .releasing
        }
    }
    
    func releaseSphere() {
        guard gameState == .releasing, releasePosition != nil else { return }
        
        gameState = .inProgress
        sphere.velocity = CGVector(dx: 0, dy: 0)
        startGameLoop()
    }
    
    func nudgeSphere(direction: CGFloat) {
        guard gameState == .inProgress, nudgesRemaining > 0 else { return }
        
        nudgesRemaining -= 1
        sphere.applyNudge(direction: direction)
    }
    
    private func startGameLoop() {
        displayLink = CADisplayLink(target: self, selector: #selector(gameLoop))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    private func stopGameLoop() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    @objc private func gameLoop() {
        guard gameState == .inProgress else {
            stopGameLoop()
            return
        }
        
        // Apply gravity
        sphere.applyGravity(multiplier: currentDifficulty.speedMultiplier)
        
        // Update position
        sphere.updatePosition()
        
        // Check wall collisions
        handleWallCollisions()
        
        // Check obstacle collisions
        handleObstacleCollisions()
        
        // Check if landed
        checkLanding()
        
        // Publish changes
        objectWillChange.send()
    }
    
    private func handleWallCollisions() {
        // Left wall
        if sphere.position.x - sphere.radius < 0 {
            sphere.position.x = sphere.radius
            sphere.velocity.dx = abs(sphere.velocity.dx) * 0.7
        }
        
        // Right wall
        if sphere.position.x + sphere.radius > boardSize.width {
            sphere.position.x = boardSize.width - sphere.radius
            sphere.velocity.dx = -abs(sphere.velocity.dx) * 0.7
        }
        
        // Top wall (prevent going above board)
        if sphere.position.y - sphere.radius < 0 {
            sphere.position.y = sphere.radius
            sphere.velocity.dy = abs(sphere.velocity.dy) * 0.5
        }
    }
    
    func cleanup() {
        stopGameLoop()
    }
    
    private func handleObstacleCollisions() {
        for obstacle in obstacles {
            let dx = sphere.position.x - obstacle.position.x
            let dy = sphere.position.y - obstacle.position.y
            let distance = hypot(dx, dy)
            
            // Prevent division by zero
            guard distance > 0.001 else { continue }
            
            let minDistance = sphere.radius + obstacle.size / 2
            
            if distance < minDistance {
                // Calculate collision normal
                let normalX = dx / distance
                let normalY = dy / distance
                
                // Move sphere out of obstacle
                sphere.position.x = obstacle.position.x + normalX * (minDistance + 1)
                sphere.position.y = obstacle.position.y + normalY * (minDistance + 1)
                
                // Bounce
                sphere.bounce(normal: CGVector(dx: normalX, dy: normalY), dampening: 0.75)
                
                // Track hit
                if !hitObstacles.contains(obstacle.id) {
                    hitObstacles.insert(obstacle.id)
                    totalBounces += 1
                }
            }
        }
    }
    
    private func checkLanding() {
        // Check if sphere reached bottom
        if sphere.position.y + sphere.radius >= boardSize.height - 55 {
            gameState = .landed
            
            // Determine which zone was hit - find closest zone if between zones
            var closestZone: TargetZone?
            var closestDistance: CGFloat = .infinity
            
            for zone in targetZones {
                let zoneLeft = zone.position.x - zone.width / 2
                let zoneRight = zone.position.x + zone.width / 2
                
                if sphere.position.x >= zoneLeft && sphere.position.x <= zoneRight {
                    landedZone = zone
                    closestZone = nil
                    break
                }
                
                // Track closest zone for edge cases
                let distanceToZone = min(abs(sphere.position.x - zoneLeft), abs(sphere.position.x - zoneRight))
                if distanceToZone < closestDistance {
                    closestDistance = distanceToZone
                    closestZone = zone
                }
            }
            
            // If landed between zones, assign closest zone
            if landedZone == nil && closestZone != nil {
                landedZone = closestZone
            }
            
            // Complete the game
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.gameState = .completed
            }
            
            stopGameLoop()
        }
    }
    
    func calculateResult() -> GameResult? {
        guard let zone = landedZone else {
            // Landed outside zones
            return GameResult(
                accuracy: 30,
                flowPointsEarned: 0,
                energyShardsEarned: 0,
                stabilityMarksEarned: 0,
                landedInGoldenZone: false
            )
        }
        
        // Calculate accuracy based on distance from golden zone center
        let goldenZone = targetZones.first { $0.isGolden }
        let distanceFromGolden = abs(sphere.position.x - (goldenZone?.position.x ?? boardSize.width / 2))
        let normalizedDistance = min(distanceFromGolden / maxAccuracyDistance, 1.0)
        let baseAccuracy = (1.0 - normalizedDistance) * 100
        
        // Bonus for landing in current zone
        let zoneBonus = zone.isGolden ? 15.0 : (zone.pointMultiplier > 1 ? 10.0 : 5.0)
        let accuracy = min(baseAccuracy + zoneBonus, 100)
        
        // Calculate rewards
        let isSuccess = accuracy >= 50
        let levelMultiplier = Double(currentLevel)
        let difficultyMultiplier: Double = {
            switch currentDifficulty {
            case .easy: return 1.0
            case .normal: return 1.5
            case .hard: return 2.0
            }
        }()
        
        let flowPoints = isSuccess ? Int((10 + accuracy / 10) * levelMultiplier * difficultyMultiplier * zone.pointMultiplier) : 0
        let energyShards = isSuccess ? Int((2 + Double(totalBounces) * 0.5) * difficultyMultiplier) : 0
        let stabilityMarks = isSuccess && accuracy >= 75 ? Int(3 * difficultyMultiplier) : 0
        
        return GameResult(
            accuracy: accuracy,
            flowPointsEarned: flowPoints,
            energyShardsEarned: energyShards,
            stabilityMarksEarned: stabilityMarks,
            landedInGoldenZone: zone.isGolden
        )
    }
}

// MARK: - Thread-safe Random Number Generator
struct RandomNumberGeneratorWithSeed: RandomNumberGenerator {
    private var state: UInt64
    
    init(seed: UInt64) {
        self.state = seed == 0 ? 1 : seed
    }
    
    mutating func next() -> UInt64 {
        // xorshift64 algorithm
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
    
    mutating func nextDouble() -> Double {
        return Double(next() % 1000000) / 1000000.0
    }
}

