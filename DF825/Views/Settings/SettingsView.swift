//
//  SettingsView.swift
//  DF825
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showResetConfirmation = false
    @State private var isResetting = false
    
    var body: some View {
        ZStack {
            Color("DeepNavyBlue")
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    Text("Settings")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color("SoftWhite"))
                        .padding(.top, 60)
                    
                    // Statistics Overview
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Statistics Overview")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        VStack(spacing: 0) {
                            StatisticsRow(
                                label: "Total Levels Completed",
                                value: "\(gameManager.progress.totalCompletedLevels) / 30"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Best Overall Accuracy",
                                value: "\(Int(gameManager.progress.overallAccuracy))%"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Total Flow Points",
                                value: "\(gameManager.progress.totalFlowPoints)"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Total Energy Shards",
                                value: "\(gameManager.progress.totalEnergyShards)"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Total Stability Marks",
                                value: "\(gameManager.progress.totalStabilityMarks)"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Easy Mode Progress",
                                value: "\(gameManager.progress.completedCount(for: .easy)) / 10"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Normal Mode Progress",
                                value: "\(gameManager.progress.completedCount(for: .normal)) / 10"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Hard Mode Progress",
                                value: "\(gameManager.progress.completedCount(for: .hard)) / 10"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Board Styles Unlocked",
                                value: "\(gameManager.progress.unlockedBoardStyles.count) / 4"
                            )
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            StatisticsRow(
                                label: "Visual Effects Unlocked",
                                value: "\(gameManager.progress.unlockedVisualEffects.count) / 3"
                            )
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("DeepNavyBlue").opacity(0.5))
                        )
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("MutedBlue").opacity(0.4))
                    )
                    .padding(.horizontal, 24)
                    
                    // Reset Progress Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Data Management")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        VStack(spacing: 12) {
                            Text("Resetting your progress will clear all completed levels, collected rewards, and unlocked items. This action cannot be undone.")
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundColor(Color("SoftWhite").opacity(0.6))
                                .fixedSize(horizontal: false, vertical: true)
                            
                            Button(action: {
                                showResetConfirmation = true
                            }) {
                                HStack(spacing: 10) {
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.system(size: 16, weight: .semibold))
                                    
                                    Text("Reset Progress")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                }
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.red.opacity(0.5), lineWidth: 1)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14)
                                                .fill(Color.red.opacity(0.1))
                                        )
                                )
                            }
                            .disabled(isResetting)
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("MutedBlue").opacity(0.4))
                    )
                    .padding(.horizontal, 24)
                    
                    // Game Info
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Game Type")
                                    .font(.system(size: 15, weight: .regular, design: .rounded))
                                    .foregroundColor(Color("SoftWhite").opacity(0.6))
                                
                                Spacer()
                                
                                Text("Gravity Path Challenge")
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundColor(Color("SoftWhite"))
                            }
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            HStack {
                                Text("Total Levels")
                                    .font(.system(size: 15, weight: .regular, design: .rounded))
                                    .foregroundColor(Color("SoftWhite").opacity(0.6))
                                
                                Spacer()
                                
                                Text("30 (10 per difficulty)")
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundColor(Color("SoftWhite"))
                            }
                            
                            Divider()
                                .background(Color("SoftWhite").opacity(0.1))
                            
                            HStack {
                                Text("Core Mechanic")
                                    .font(.system(size: 15, weight: .regular, design: .rounded))
                                    .foregroundColor(Color("SoftWhite").opacity(0.6))
                                
                                Spacer()
                                
                                Text("Timing & Precision")
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundColor(Color("SoftWhite"))
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("DeepNavyBlue").opacity(0.5))
                        )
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
            
            // Reset confirmation overlay
            if showResetConfirmation {
                ResetConfirmationView(
                    onConfirm: {
                        performReset()
                    },
                    onCancel: {
                        showResetConfirmation = false
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showResetConfirmation)
    }
    
    private func performReset() {
        isResetting = true
        
        // Small delay for visual feedback
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            gameManager.resetProgress()
            isResetting = false
            showResetConfirmation = false
        }
    }
}

// MARK: - Statistics Row
struct StatisticsRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundColor(Color("SoftWhite").opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Color("ElectricCyan"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Reset Confirmation View
struct ResetConfirmationView: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    onCancel()
                }
            
            VStack(spacing: 24) {
                // Warning icon
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.red)
                }
                
                // Text
                VStack(spacing: 12) {
                    Text("Reset All Progress?")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Color("SoftWhite"))
                    
                    Text("This will permanently delete all your completed levels, rewards, and unlocks. You'll start from the beginning.")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundColor(Color("SoftWhite").opacity(0.7))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                
                // Buttons
                VStack(spacing: 12) {
                    Button(action: onConfirm) {
                        Text("Yes, Reset Everything")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.red)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    Button(action: onCancel) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(Color("SoftWhite"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color("MutedBlue"))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 32)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color("DeepNavyBlue"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 32)
        }
    }
}

#Preview {
    SettingsView(gameManager: GameManager())
}

