//
//  ContentView.swift
//  SWT5
//
//  Created by Dornell Mister on 2/3/26.
//

import SwiftUI
import Combine

struct DodgeGameView: View {
    @StateObject private var game = DodgeGame()
    
    var body: some View {
        Text("El oh El, welcome To The Phone View; Please Play This Game On An Apple Watch")
//        #if os(watch)
//        gameContent
//            .focusable()
//            .digitalCrownRotation(
//                $game.crownAccumulator,
//                from: 0,
//                through: 1,
//                by: 0.01,
//                sensitivity: .medium,
//                isContinuous: false,
//                isHapticFeedbackEnabled: true
//            )
//            .onChange(of: game.crownAccumulator) { oldValue, newValue in
//                game.updatePlayerFromCrown(newValue)
//            }
//        #endif
    }
    var gameContent: some View {
        ZStack {
            // SCROLLING BACKGROUND - Replace "gameBackground" with your JPG asset name
            ScrollingImageBackground(
                imageName: "gameBackground", // ⬅️ REPLACE WITH YOUR JPG ASSET NAME
                isPlaying: game.state == .playing
            )
            
            // Game Area
            GeometryReader { geometry in
                ZStack {
                    // PLAYER - Replace "playerImage" with your player asset name
                    Image("madCodey") // ⬅️ REPLACE WITH YOUR PLAYER ASSET NAME
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                        .opacity(game.isHit ? 0.5 : 1.0)
                        .overlay(
                            game.isHit ? Color.red.opacity(0.5) : Color.clear
                        )
                        .position(
                            x: game.playerPosition * geometry.size.width,
                            y: geometry.size.height - 20
                        )
                    
                    // OBSTACLES & COLLECTIBLES
                    ForEach(game.obstacles) { obstacle in
                        Group {
                            switch obstacle.type {
                            case .badObstacle1:
                                // BAD OBSTACLE 1 - Replace "obstacle1" with your first bad obstacle
                                Image("obstacle1") // ⬅️ REPLACE WITH YOUR FIRST BAD OBSTACLE ASSET
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 20, height: 20)
                                
                            case .badObstacle2:
                                // BAD OBSTACLE 2 - Replace "obstacle2" with your second bad obstacle
                                Image("obstacle2") // ⬅️ REPLACE WITH YOUR SECOND BAD OBSTACLE ASSET
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 22, height: 22)
                                
                            case .badObstacle3:
                                // BAD OBSTACLE 3 - Replace "obstacle3" with your third bad obstacle
                                Image("obstacle3") // ⬅️ REPLACE WITH YOUR THIRD BAD OBSTACLE ASSET
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 18, height: 18)
                                
                            case .fish:
                                // COLLECTIBLE FISH - Replace "fishCollectible" with your fish asset
                                Image("fishCollectible") // ⬅️ REPLACE WITH YOUR FISH ASSET
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 24, height: 24)
                                    .overlay(
                                        // Optional: Add a glow effect to make it stand out
                                        Circle()
                                            .stroke(Color.yellow.opacity(0.5), lineWidth: 2)
                                            .frame(width: 28, height: 28)
                                    )
                            }
                        }
                        .rotationEffect(.degrees(obstacle.rotation))
                        .position(
                            x: obstacle.xPosition * geometry.size.width,
                            y: obstacle.yPosition * geometry.size.height
                        )
                    }
                }
                .onAppear {
                    game.screenSize = geometry.size
                }
            }
            
            // UI Overlay
            VStack {
                HStack {
                    // Timer
                    Text("\(game.timeRemaining, specifier: "%.1f")s")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 2)
                    
                    Spacer()
                    
                    // Points Display
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                        Text("\(game.points)")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                    .shadow(color: .black, radius: 2)
                    
                    Spacer()
                    
                    // Dodged obstacles score
                    Text("\(game.score)")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 2)
                }
                .padding(.horizontal, 8)
                .padding(.top, 4)
                
                Spacer()
                
                if game.state == .gameOver {
                    VStack(spacing: 12) {
                        Text(game.survivedFullTime ? "Won!" : "Hit!")
                            .font(.title3)
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 3)
                        
                        VStack(spacing: 4) {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text("Points: \(game.points)")
                            }
                            .font(.footnote)
                            .foregroundColor(.white)
                            
                            Text("Dodged: \(game.score)")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .shadow(color: .black, radius: 2)
                        
                        Button("Again") {
                            game.reset()
                        }
                        .buttonStyle(.borderedProminent)
                        .font(.caption)
                    }
                } else if game.state == .ready {
                    VStack(spacing: 10) {
                        Text("Dodge!")
                            .font(.title2)
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 3)
                        Text("Turn crown")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                        Text("Collect 🐟 for bonus!")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                            .shadow(color: .black, radius: 2)
                        Button("Start") {
                            game.start()
                        }
                        .buttonStyle(.borderedProminent)
                        .font(.caption)
                    }
                }
            }
        }
    }
    

}

// MARK: - Scrolling Image Background
struct ScrollingImageBackground: View {
    let imageName: String
    let isPlaying: Bool
    @State private var offset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // First instance of background
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                
                // Second instance for seamless loop
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            }
            .offset(y: offset)
            .onAppear {
                if isPlaying {
                    startScrolling(screenHeight: geometry.size.height)
                }
            }
            .onChange(of: isPlaying) { oldValue, newValue in
                if newValue {
                    offset = 0
                    startScrolling(screenHeight: geometry.size.height)
                } else {
                    offset = 0
                }
            }
        }
        .ignoresSafeArea()
    }
    
    private func startScrolling(screenHeight: CGFloat) {
        withAnimation(.linear(duration: 5.0).repeatForever(autoreverses: false)) {
            offset = -screenHeight
        }
    }
}

// MARK: - Game State
class DodgeGame: ObservableObject {
    @Published var playerPosition: Double
    @Published var obstacles: [Obstacle]
    @Published var score: Int // Obstacles dodged
    @Published var points: Int // Points from collecting fish
    @Published var timeRemaining: Double
    @Published var state: GameState
    @Published var isHit: Bool
    @Published var survivedFullTime: Bool
    @Published var crownAccumulator: Double
    
    var screenSize: CGSize = .zero
    
    private var gameTimer: Timer?
    private var spawnTimer: Timer?
    private var updateTimer: Timer?
    private let gameDuration: Double = 8.0
    private let spawnInterval: TimeInterval = 0.6
    private let obstacleSpeed: Double = 2.5
    
    // CONFIGURE THIS: Chance of spawning a fish (0.0 to 1.0)
    private let fishSpawnChance: Double = 0.25 // 25% chance ⬅️ ADJUST THIS
    
    // CONFIGURE THIS: Points awarded per fish collected
    private let pointsPerFish: Int = 10 // ⬅️ ADJUST THIS
    
    enum GameState {
        case ready, playing, gameOver
    }
    
    init() {
        self.playerPosition = 0.5
        self.obstacles = []
        self.score = 0
        self.points = 0
        self.timeRemaining = 8.0
        self.state = .ready
        self.isHit = false
        self.survivedFullTime = false
        self.crownAccumulator = 0.5
    }
    
    func updatePlayerFromCrown(_ value: Double) {
        guard state == .playing else { return }
        playerPosition = value
    }
    
    @MainActor
    func start() {
        state = .playing
        timeRemaining = gameDuration
        score = 0
        points = 0
        obstacles = []
        isHit = false
        survivedFullTime = false
        playerPosition = 0.5
        crownAccumulator = 0.5
        
        startTimers()
    }
    
    @MainActor
    func reset() {
        stopTimers()
        state = .ready
        obstacles = []
        score = 0
        points = 0
        timeRemaining = gameDuration
        isHit = false
        survivedFullTime = false
        playerPosition = 0.5
        crownAccumulator = 0.5
    }
    
    @MainActor
    private func startTimers() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.timeRemaining -= 0.1
                
                if self.timeRemaining <= 0 {
                    self.survivedFullTime = true
                    self.endGame()
                }
            }
        }
        
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.spawnObstacle()
            }
        }
        
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                guard self.state == .playing else { return }
                self.updateObstacles()
            }
        }
    }
    
    @MainActor
    private func stopTimers() {
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        updateTimer?.invalidate()
        gameTimer = nil
        spawnTimer = nil
        updateTimer = nil
    }
    
    private func spawnObstacle() {
        // Randomly decide if this should be a fish or a bad obstacle
        let isFish = Double.random(in: 0...1) < fishSpawnChance
        
        let obstacleType: ObstacleType
        if isFish {
            obstacleType = .fish
        } else {
            // Randomly pick one of the 3 bad obstacles
            let randomBad = Int.random(in: 0...2)
            obstacleType = [.badObstacle1, .badObstacle2, .badObstacle3][randomBad]
        }
        
        let obstacle = Obstacle(
            xPosition: Double.random(in: 0.15...0.85),
            yPosition: -0.05,
            rotation: Double.random(in: 0...360),
            type: obstacleType
        )
        obstacles.append(obstacle)
    }
    
    private func updateObstacles() {
        for i in obstacles.indices {
            obstacles[i].yPosition += 0.016 / obstacleSpeed
            // Make obstacles rotate as they fall
            obstacles[i].rotation += 3.0
        }
        
        let initialCount = obstacles.count
        obstacles.removeAll { obstacle in
            obstacle.yPosition > 1.05
        }
        
        // Award points for dodging bad obstacles only
        let removed = initialCount - obstacles.count
        score += removed
        
        checkCollisions()
    }
    
    private func checkCollisions() {
        guard screenSize.width > 0 else { return }
        
        let playerRadius = 15.0 / screenSize.width // ⬅️ Adjust to match your player image size
        let obstacleRadius = 10.0 / screenSize.width // ⬅️ Adjust to match your obstacle sizes
        let playerY = (screenSize.height - 20) / screenSize.height
        
        // Check each obstacle for collision
        var obstaclesToRemove: [UUID] = []
        
        for obstacle in obstacles {
            let dx = obstacle.xPosition - playerPosition
            let dy = obstacle.yPosition - playerY
            let distance = sqrt(dx * dx + dy * dy)
            
            if distance < (playerRadius + obstacleRadius) {
                if obstacle.type == .fish {
                    // Collected a fish! Add points and remove it
                    collectFish()
                    obstaclesToRemove.append(obstacle.id)
                } else {
                    // Hit a bad obstacle - game over
                    hitObstacle()
                    return
                }
            }
        }
        
        // Remove collected fish
        obstacles.removeAll { obstaclesToRemove.contains($0.id) }
    }
    
    private func collectFish() {
        points += pointsPerFish
        // Optional: Add haptic feedback
        #if os(watchOS)
        WKInterfaceDevice.current().play(.success)
        #endif
    }
    
    private func hitObstacle() {
        isHit = true
        endGame()
    }
    
    @MainActor
    private func endGame() {
        stopTimers()
        state = .gameOver
    }
}

// MARK: - Obstacle Type Enum
enum ObstacleType {
    case badObstacle1
    case badObstacle2
    case badObstacle3
    case fish // Collectible!
}

// MARK: - Obstacle Model
struct Obstacle: Identifiable {
    let id = UUID()
    var xPosition: Double // 0 to 1
    var yPosition: Double // 0 to 1
    var rotation: Double = 0
    var type: ObstacleType
}

// MARK: - Preview
#Preview {
    DodgeGameView()
}
