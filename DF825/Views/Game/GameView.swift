//
//  GameView.swift
//  DF825
//

import SwiftUI
import UIKit

struct GameView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var isPresented: Bool
    @StateObject private var gameEngine = GameEngine()
    @State private var showResult = false
    @State private var gameResult: GameResult?
    
    var body: some View {
        ZStack {
            Color("DeepNavyBlue")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                GameHeaderView(
                    level: gameManager.currentLevel,
                    difficulty: gameManager.selectedDifficulty,
                    nudgesRemaining: gameEngine.nudgesRemaining,
                    onClose: { isPresented = false }
                )
                
                // Game Board
                GeometryReader { geometry in
                    GameBoardView(
                        gameEngine: gameEngine,
                        boardSize: geometry.size
                    )
                }
                .padding(.horizontal, 16)
                
                // Controls
                GameControlsView(
                    gameEngine: gameEngine,
                    onRelease: {
                        gameEngine.releaseSphere()
                    },
                    onNudgeLeft: {
                        gameEngine.nudgeSphere(direction: -1)
                    },
                    onNudgeRight: {
                        gameEngine.nudgeSphere(direction: 1)
                    }
                )
                .padding(.bottom, 40)
            }
            
            // Result overlay
            if showResult, let result = gameResult {
                GameResultView(
                    result: result,
                    level: gameManager.currentLevel,
                    onRetry: {
                        showResult = false
                        gameEngine.resetGame(
                            difficulty: gameManager.selectedDifficulty,
                            level: gameManager.currentLevel
                        )
                    },
                    onNext: {
                        if result.isSuccess && gameManager.currentLevel < 10 {
                            gameManager.currentLevel += 1
                        }
                        showResult = false
                        gameEngine.resetGame(
                            difficulty: gameManager.selectedDifficulty,
                            level: gameManager.currentLevel
                        )
                    },
                    onExit: {
                        isPresented = false
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .onAppear {
            gameEngine.resetGame(
                difficulty: gameManager.selectedDifficulty,
                level: gameManager.currentLevel
            )
        }
        .onDisappear {
            gameEngine.cleanup()
        }
        .onChange(of: gameEngine.gameState) { newState in
            if newState == .completed {
                if let result = gameEngine.calculateResult() {
                    gameResult = result
                    gameManager.completeLevel(result: result)
                    
                    // Haptic feedback
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(result.isSuccess ? .success : .warning)
                    
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showResult = true
                    }
                }
            }
        }
    }
}

// MARK: - Game Header
struct GameHeaderView: View {
    let level: Int
    let difficulty: Difficulty
    let nudgesRemaining: Int
    let onClose: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("SoftWhite").opacity(0.7))
                    .frame(width: 44, height: 44)
                    .background(Color("MutedBlue").opacity(0.5))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Close game")
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("Level \(level)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color("SoftWhite"))
                
                Text(difficulty.rawValue)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(Color("ElectricCyan"))
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Level \(level), \(difficulty.rawValue) difficulty")
            
            Spacer()
            
            // Nudge counter
            HStack(spacing: 4) {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 14, weight: .semibold))
                Text("\(nudgesRemaining)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundColor(Color("WarmGoldAccent"))
            .frame(width: 60, height: 44)
            .background(Color("MutedBlue").opacity(0.5))
            .clipShape(Capsule())
            .accessibilityLabel("\(nudgesRemaining) nudges remaining")
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 12)
    }
}

// MARK: - Game Board
struct GameBoardView: View {
    @ObservedObject var gameEngine: GameEngine
    let boardSize: CGSize
    
    var body: some View {
        ZStack {
            // Board background
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color("MutedBlue").opacity(0.4),
                            Color("DeepNavyBlue").opacity(0.8)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color("ElectricCyan").opacity(0.2), lineWidth: 1)
                )
            
            // Release zone indicator
            if gameEngine.gameState == .ready {
                VStack {
                    HStack {
                        Spacer()
                        
                        Text("Tap & hold to aim")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color("ElectricCyan").opacity(0.7))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color("MutedBlue").opacity(0.6))
                            )
                        
                        Spacer()
                    }
                    .padding(.top, 30)
                    
                    Spacer()
                }
            }
            
            // Obstacles
            ForEach(gameEngine.obstacles) { obstacle in
                ObstacleView(obstacle: obstacle, isHit: gameEngine.hitObstacles.contains(obstacle.id))
            }
            
            // Target zones
            HStack(spacing: 4) {
                ForEach(gameEngine.targetZones) { zone in
                    TargetZoneView(zone: zone, isLanded: gameEngine.landedZone?.id == zone.id)
                }
            }
            .position(x: boardSize.width / 2, y: boardSize.height - 40)
            
            // Energy sphere
            if gameEngine.gameState != .ready || gameEngine.releasePosition != nil {
                EnergySphereView(
                    sphere: gameEngine.sphere,
                    showTrail: gameEngine.gameState == .inProgress
                )
            }
            
            // Release position indicator
            if let releasePos = gameEngine.releasePosition, gameEngine.gameState == .releasing {
                VStack(spacing: 0) {
                    Circle()
                        .fill(Color("ElectricCyan").opacity(0.3))
                        .frame(width: 40, height: 40)
                    
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color("ElectricCyan").opacity(0.5), Color.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 2, height: 60)
                }
                .position(x: releasePos, y: 50)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if gameEngine.gameState == .ready || gameEngine.gameState == .releasing {
                        let clampedX = max(40, min(boardSize.width - 40, value.location.x))
                        gameEngine.setReleasePosition(clampedX)
                    }
                }
                .onEnded { _ in
                    // Position is set, wait for release button
                }
        )
        .onAppear {
            gameEngine.setBoardSize(boardSize)
        }
        .onChange(of: boardSize) { newSize in
            gameEngine.setBoardSize(newSize)
        }
    }
}

// MARK: - Obstacle View
struct ObstacleView: View {
    let obstacle: Obstacle
    let isHit: Bool
    
    @State private var glowAnimation = false
    
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        isHit ? Color("WarmGoldAccent") : Color("ElectricCyan"),
                        (isHit ? Color("WarmGoldAccent") : Color("ElectricCyan")).opacity(0.4)
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: obstacle.size / 2
                )
            )
            .frame(width: obstacle.size, height: obstacle.size)
            .overlay(
                Circle()
                    .stroke(
                        isHit ? Color("WarmGoldAccent") : Color("ElectricCyan").opacity(0.6),
                        lineWidth: 2
                    )
                    .scaleEffect(glowAnimation && isHit ? 1.5 : 1)
                    .opacity(glowAnimation && isHit ? 0 : 1)
            )
            .position(obstacle.position)
            .onChange(of: isHit) { newValue in
                if newValue {
                    withAnimation(.easeOut(duration: 0.3)) {
                        glowAnimation = true
                    }
                }
            }
    }
}

// MARK: - Target Zone View
struct TargetZoneView: View {
    let zone: TargetZone
    let isLanded: Bool
    
    @State private var pulseAnimation = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    zone.isGolden ?
                    Color("WarmGoldAccent").opacity(isLanded ? 0.8 : 0.4) :
                    Color("ElectricCyan").opacity(isLanded ? 0.6 : 0.25)
                )
            
            RoundedRectangle(cornerRadius: 8)
                .stroke(
                    zone.isGolden ? Color("WarmGoldAccent") : Color("ElectricCyan").opacity(0.6),
                    lineWidth: isLanded ? 3 : 1
                )
                .scaleEffect(pulseAnimation && isLanded ? 1.1 : 1)
                .opacity(pulseAnimation && isLanded ? 0 : 1)
            
            if zone.isGolden {
                Image(systemName: "star.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color("WarmGoldAccent"))
            }
        }
        .frame(width: zone.width, height: 28)
        .onChange(of: isLanded) { newValue in
            if newValue {
                withAnimation(.easeOut(duration: 0.4).repeatCount(2)) {
                    pulseAnimation = true
                }
            }
        }
    }
}

// MARK: - Energy Sphere View
struct EnergySphereView: View {
    let sphere: EnergySphere
    let showTrail: Bool
    
    var body: some View {
        ZStack {
            // Trail effect
            if showTrail {
                ForEach(0..<5, id: \.self) { index in
                    Circle()
                        .fill(Color("ElectricCyan").opacity(0.15 - Double(index) * 0.03))
                        .frame(
                            width: sphere.radius * 2 - CGFloat(index) * 3,
                            height: sphere.radius * 2 - CGFloat(index) * 3
                        )
                        .offset(
                            x: -sphere.velocity.dx * CGFloat(index) * 0.5,
                            y: -sphere.velocity.dy * CGFloat(index) * 0.5
                        )
                }
            }
            
            // Sphere glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("ElectricCyan").opacity(0.3),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: sphere.radius,
                        endRadius: sphere.radius * 2.5
                    )
                )
                .frame(width: sphere.radius * 5, height: sphere.radius * 5)
            
            // Main sphere
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white,
                            Color("ElectricCyan"),
                            Color("ElectricCyan").opacity(0.7)
                        ],
                        center: UnitPoint(x: 0.3, y: 0.3),
                        startRadius: 0,
                        endRadius: sphere.radius
                    )
                )
                .frame(width: sphere.radius * 2, height: sphere.radius * 2)
                .shadow(color: Color("ElectricCyan").opacity(0.5), radius: 8)
        }
        .position(sphere.position)
    }
}

// MARK: - Game Controls
struct GameControlsView: View {
    @ObservedObject var gameEngine: GameEngine
    let onRelease: () -> Void
    let onNudgeLeft: () -> Void
    let onNudgeRight: () -> Void
    
    @State private var releaseButtonScale: CGFloat = 1.0
    @State private var leftNudgeScale: CGFloat = 1.0
    @State private var rightNudgeScale: CGFloat = 1.0
    
    private let impactFeedback = UIImpactFeedbackGenerator(style: .light)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        HStack(spacing: 20) {
            // Left nudge
            Button(action: {
                if gameEngine.gameState == .inProgress && gameEngine.nudgesRemaining > 0 {
                    impactFeedback.impactOccurred()
                    withAnimation(.spring(response: 0.2)) {
                        leftNudgeScale = 0.9
                    }
                    onNudgeLeft()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        leftNudgeScale = 1.0
                    }
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(
                        gameEngine.nudgesRemaining > 0 && gameEngine.gameState == .inProgress ?
                        Color("SoftWhite") : Color("SoftWhite").opacity(0.3)
                    )
                    .frame(width: 70, height: 70)
                    .background(
                        Circle()
                            .fill(Color("MutedBlue").opacity(0.6))
                            .overlay(
                                Circle()
                                    .stroke(Color("ElectricCyan").opacity(0.3), lineWidth: 1)
                            )
                    )
                    .scaleEffect(leftNudgeScale)
            }
            .disabled(gameEngine.gameState != .inProgress || gameEngine.nudgesRemaining == 0)
            .accessibilityLabel("Nudge left")
            
            // Release button
            Button(action: {
                if gameEngine.gameState == .releasing {
                    heavyImpact.impactOccurred()
                    withAnimation(.spring(response: 0.2)) {
                        releaseButtonScale = 0.9
                    }
                    onRelease()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        releaseButtonScale = 1.0
                    }
                }
            }) {
                ZStack {
                    Circle()
                        .fill(
                            gameEngine.gameState == .releasing ?
                            LinearGradient(
                                colors: [Color("ElectricCyan"), Color("ElectricCyan").opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [Color("MutedBlue"), Color("MutedBlue").opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 90, height: 90)
                        .shadow(
                            color: gameEngine.gameState == .releasing ?
                            Color("ElectricCyan").opacity(0.4) : Color.clear,
                            radius: 15
                        )
                    
                    VStack(spacing: 4) {
                        Image(systemName: gameEngine.gameState == .releasing ? "arrow.down.circle.fill" : "hand.tap.fill")
                            .font(.system(size: 28))
                        
                        Text(gameEngine.gameState == .releasing ? "Release" : "Aim")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(
                        gameEngine.gameState == .releasing ?
                        Color("DeepNavyBlue") : Color("SoftWhite").opacity(0.5)
                    )
                }
                .scaleEffect(releaseButtonScale)
            }
            .disabled(gameEngine.gameState != .releasing)
            .accessibilityLabel(gameEngine.gameState == .releasing ? "Release sphere" : "Aim first")
            
            // Right nudge
            Button(action: {
                if gameEngine.gameState == .inProgress && gameEngine.nudgesRemaining > 0 {
                    impactFeedback.impactOccurred()
                    withAnimation(.spring(response: 0.2)) {
                        rightNudgeScale = 0.9
                    }
                    onNudgeRight()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        rightNudgeScale = 1.0
                    }
                }
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(
                        gameEngine.nudgesRemaining > 0 && gameEngine.gameState == .inProgress ?
                        Color("SoftWhite") : Color("SoftWhite").opacity(0.3)
                    )
                    .frame(width: 70, height: 70)
                    .background(
                        Circle()
                            .fill(Color("MutedBlue").opacity(0.6))
                            .overlay(
                                Circle()
                                    .stroke(Color("ElectricCyan").opacity(0.3), lineWidth: 1)
                            )
                    )
                    .scaleEffect(rightNudgeScale)
            }
            .disabled(gameEngine.gameState != .inProgress || gameEngine.nudgesRemaining == 0)
            .accessibilityLabel("Nudge right")
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Game Result View
struct GameResultView: View {
    let result: GameResult
    let level: Int
    let onRetry: () -> Void
    let onNext: () -> Void
    let onExit: () -> Void
    
    @State private var animateIn = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Result icon
                ZStack {
                    Circle()
                        .fill(
                            result.isSuccess ?
                            Color("ElectricCyan").opacity(0.2) :
                            Color.red.opacity(0.2)
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: result.isSuccess ? "checkmark.circle.fill" : "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(result.isSuccess ? Color("ElectricCyan") : Color.red.opacity(0.8))
                }
                .scaleEffect(animateIn ? 1 : 0.5)
                .opacity(animateIn ? 1 : 0)
                
                // Title
                Text(result.isSuccess ? "Excellent!" : "Try Again")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color("SoftWhite"))
                
                // Stats
                VStack(spacing: 16) {
                    ResultStatRow(icon: "target", label: "Accuracy", value: "\(Int(result.accuracy))%")
                    
                    if result.isSuccess {
                        ResultStatRow(icon: "bolt.fill", label: "Flow Points", value: "+\(result.flowPointsEarned)")
                        ResultStatRow(icon: "diamond.fill", label: "Energy Shards", value: "+\(result.energyShardsEarned)")
                        ResultStatRow(icon: "shield.fill", label: "Stability Marks", value: "+\(result.stabilityMarksEarned)")
                    }
                    
                    if result.landedInGoldenZone {
                        HStack(spacing: 8) {
                            Image(systemName: "star.fill")
                                .foregroundColor(Color("WarmGoldAccent"))
                            Text("Golden Zone Bonus!")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("WarmGoldAccent"))
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color("MutedBlue").opacity(0.6))
                )
                .padding(.horizontal, 24)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 20)
                
                // Buttons
                VStack(spacing: 12) {
                    if result.isSuccess && level < 10 {
                        Button(action: onNext) {
                            HStack(spacing: 8) {
                                Text("Next Level")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(Color("DeepNavyBlue"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color("ElectricCyan"))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    
                    Button(action: onRetry) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Retry")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(Color("SoftWhite"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color("MutedBlue"))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    Button(action: onExit) {
                        Text("Exit")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(Color("SoftWhite").opacity(0.7))
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 24)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 30)
            }
            .padding(.vertical, 32)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color("DeepNavyBlue"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(
                                result.isSuccess ? Color("ElectricCyan").opacity(0.3) : Color.red.opacity(0.3),
                                lineWidth: 1
                            )
                    )
            )
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                animateIn = true
            }
        }
    }
}

// MARK: - Result Stat Row
struct ResultStatRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(Color("ElectricCyan"))
                    .frame(width: 24)
                
                Text(label)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(Color("SoftWhite").opacity(0.7))
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(Color("SoftWhite"))
        }
    }
}

#Preview {
    GameView(gameManager: GameManager(), isPresented: .constant(true))
}

