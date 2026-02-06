//
//  ContentView.swift
//  SWT5
//
//  Created by Dornell Mister on 2/3/26.
//

import SwiftUI
import Combine
import AVFoundation

struct DodgeGameView: View {
    @StateObject private var game = DodgeGame()
    
    var body: some View {


        gameContent
            .focusable()
            .focusEffectDisabled() // to stop crown warning
            .digitalCrownRotation(
                $game.crownAccumulator,
                from: 0,
                through: 1,
                by: 0.01,
                sensitivity: .medium,
                isContinuous: false,
                isHapticFeedbackEnabled: true
            )
            .onChange(of: game.crownAccumulator) { oldValue, newValue in
                game.updatePlayerFromCrown(newValue)
            }

    }
    var gameContent: some View {
        ZStack {
            // SCROLLING BACKGROUND - Replace "gameBackground" with your JPG asset name
            ScrollingImageBackground(
                imageName: "iceBG3", // ⬅️ REPLACE WITH YOUR JPG ASSET NAME
                isPlaying: game.state == .playing
            )
            // BG nneds to be same pixel size as screen for seamlessness
            
            // Game Area
            GeometryReader { geometry in
                ZStack {
                    // Player One - Ship
                    Image("ship1")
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
                                // Mad Codey  1 - Bad Objects
                                Image("madCodey")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 20, height: 20)
                                
                            case .badObstacle2:
                                //  Evil Codey  2 - Bad Objects
                                Image("evilCodey")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 22, height: 22)
                                
                            case .badObstacle3:
                                //Fat Codey  3 - Bad Objects
                                Image("fatCodey")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 18, height: 18)
                                
                            case .fish:
                                // COLLECTIBLE FISH - Replace "fishCollectible" with your fish asset
                                Image("purpFish")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 24, height: 24)
                                    .overlay(
                                        // Optional: Glow Effect
                                        Circle()
                                            .stroke(Color.yellow.opacity(0.8), lineWidth: 2)
                                            .frame(width: 28, height: 28)
                                        
                                        //Note tO SELF:::Add Fish 3 more cases for more collectables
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
                        .shadow(color: .black, radius: 4)
                    
                    Spacer()
                    
                    // Points Counter
                    HStack(spacing: 4) {
                        Image(systemName: "fish.fill")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                        Text("\(game.points)")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                    .shadow(color: .black, radius: 4)
                    
                    Spacer()
                    
                    // Dodged Codeys Counter
                    Text("\(game.score)")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .shadow(color: .black, radius: 4)
                }
                .padding(.horizontal, 8)
                .padding(.top, 4)
                
                Spacer()
                
                if game.state == .gameOver {
                    VStack(spacing: 12) {
                        Text(game.survivedFullTime ? "Escaped!" : "Wasted!")
                            .font(.title3)
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 3)
                        
                        VStack(spacing: 4) {
                            HStack {
                                Image(systemName: "fish.fill")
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
                        
                        Button("Try Again") {
                            game.reset()
                        }
                        .buttonStyle(.borderedProminent)
                        .font(.caption)
                    }
                } else if game.state == .ready {
                    VStack(spacing: 10) {
                        Text("Escape the Angry Codeys!") // Wrap Text
                            .font(.title2)
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 3)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.center)
                        Text("Twist crown")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                        Text("Collect The 🐟")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                            .shadow(color: .black, radius: 2)
                        Button("Drive The Boat!") {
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
    @State private var timer: Timer?
    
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
                
                // Third instance for seamless loop
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                
                // Fourth instance for seamless loop
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            }
            .offset(y: offset)
            .onAppear {
                startScrolling(screenHeight: geometry.size.height)
            }
            .onChange(of: isPlaying) { oldValue, newValue in
                if newValue {
                    startScrolling(screenHeight: geometry.size.height)
                } else {
                    stopScrolling()
                }
            }
            .onDisappear {
                stopScrolling()
            }
        }
        .ignoresSafeArea()
    }
    
    private func startScrolling(screenHeight: CGFloat) {
        // Stop any existing timer
        timer?.invalidate()
        timer = nil
        
        // Start from the BOTTOM (negative offset to show bottom images first)
        offset = -screenHeight * 3  // ← Start at bottom of the stack
        
        // Create a timer-based animation for more reliable scrolling
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            offset += 0.5  // Scroll upward (positive = down the screen)
            
            // Reset when we've scrolled past one screen height
            if offset >= -screenHeight * 2 {  // ← Adjusted threshold
                offset -= screenHeight
            }
        }
    }
    
    private func stopScrolling() {
        timer?.invalidate()
        timer = nil
    }
}

// MARK: - Game State
enum GameState {
    case ready, playing, gameOver
}


class DodgeGame: ObservableObject {
    @Published var playerPosition: Double
    @Published var obstacles: [Obstacle]
    @Published var score: Int // Obstacles Avoided
    @Published var points: Int // Points From Collecting Fish
    @Published var timeRemaining: Double
    @Published var state: GameState
    @Published var isHit: Bool
    @Published var survivedFullTime: Bool
    @Published var crownAccumulator: Double
    
    var screenSize: CGSize = .zero
    
    private var audioPlayer: AVAudioPlayer?
    private var isAudioSetup = false
    
    private var gameTimer: Timer?
    private var spawnTimer: Timer?
    private var updateTimer: Timer?
    private let gameDuration: Double = 15.0
    private let spawnInterval: TimeInterval = 0.6
    private let obstacleSpeed: Double = 1.0
    
    // Chance of spawning a fish (0.0 to 1.0)
    private let fishSpawnChance: Double = 0.25 // 25% chance - Can be adjusted
    
    // Points awarded per fish collected
    private let pointsPerFish: Int = 1 // 1 Point - Can be adjusted
    
    
    init() {
        self.playerPosition = 0.5
        self.obstacles = []
        self.score = 0
        self.points = 0
        self.timeRemaining = 15.0
        self.state = .ready
        self.isHit = false
        self.survivedFullTime = false
        self.crownAccumulator = 0.5
    }
    
    private func setupAudio() {
        guard !isAudioSetup else { return }
        
        // Game music
        guard let soundURL = Bundle.main.url(forResource: "goneSurfing", withExtension: "mp3") else {
            print("Audio file not found")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.numberOfLoops = -1  // Loop forever
            audioPlayer?.prepareToPlay()
            isAudioSetup = true
        } catch {
            print("Error loading audio: \(error.localizedDescription)")
        }
    }
    
    func updatePlayerFromCrown(_ value: Double) {
        guard state == .playing else { return }
        playerPosition = value
    }
    
    @MainActor
    func start() {
        stopTimers()
        
        state = .playing
        timeRemaining = gameDuration
        score = 0
        points = 0
        obstacles = []
        isHit = false
        survivedFullTime = false
        playerPosition = 0.5
        crownAccumulator = 0.5
        
        setupAudio()
           audioPlayer?.play()
        
        startTimers()
    }
    
    @MainActor
    func reset() {
        stopTimers()  // ← Stop timers FIRST
        audioPlayer?.stop()  // ← Stop audio
        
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
            xPosition: Double.random(in: 0.25...0.75),
            yPosition: -0.05,
            rotation: 0,
            type: obstacleType
        )
        obstacles.append(obstacle)
    }
    
    private func updateObstacles() {
        guard state == .playing else { return }  // ← ADD THIS LINE AT THE TOP
        
        for i in obstacles.indices {
            obstacles[i].yPosition += 0.010 / obstacleSpeed
            // Make obstacles rotate as they fall
            //obstacles[i].rotation += 3.0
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
                    Task { @MainActor in  // ← ADD THIS WRAPPER
                        hitObstacle()
                    }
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
    
    @MainActor 
    private func hitObstacle() {
        isHit = true
        endGame()
    }
    
    @MainActor
    private func endGame() {
        guard state != .gameOver else { return }  // ← Prevent multiple calls
        
        state = .gameOver  // ← Set state FIRST, before stopping timers
        
        stopTimers()
        audioPlayer?.stop()
        obstacles = []
    }
}

// MARK: - Obstacle Type Enum
enum ObstacleType {
    case badObstacle1
    case badObstacle2
    case badObstacle3
    case fish // Collect for points!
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
