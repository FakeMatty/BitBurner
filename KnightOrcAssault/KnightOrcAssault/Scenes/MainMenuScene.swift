import SpriteKit

class MainMenuScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.06, blue: 0.04, alpha: 1)
        setupMenu()
    }

    func setupMenu() {
        let halfH = size.height / 2

        // Title
        let titleLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        titleLabel.text = "KNIGHT ORC"
        titleLabel.fontSize = 38
        titleLabel.fontColor = SKColor(red: 0.9, green: 0.75, blue: 0.3, alpha: 1)
        titleLabel.position = CGPoint(x: 0, y: halfH - 140)
        addChild(titleLabel)

        let subtitleLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        subtitleLabel.text = "ASSAULT"
        subtitleLabel.fontSize = 32
        subtitleLabel.fontColor = SKColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1)
        subtitleLabel.position = CGPoint(x: 0, y: halfH - 180)
        addChild(subtitleLabel)

        // Knight character preview
        let knight = SKShapeNode(rectOf: CGSize(width: 40, height: 56), cornerRadius: 5)
        knight.fillColor = SKColor(red: 0.3, green: 0.3, blue: 0.8, alpha: 1)
        knight.strokeColor = SKColor(red: 0.5, green: 0.5, blue: 0.9, alpha: 1)
        knight.lineWidth = 2
        knight.position = CGPoint(x: -50, y: 20)
        addChild(knight)

        let helmet = SKShapeNode(rectOf: CGSize(width: 32, height: 20), cornerRadius: 4)
        helmet.fillColor = SKColor(red: 0.6, green: 0.6, blue: 0.7, alpha: 1)
        helmet.strokeColor = SKColor(red: 0.7, green: 0.7, blue: 0.8, alpha: 1)
        helmet.position = CGPoint(x: -50, y: 52)
        addChild(helmet)

        // Sword
        let sword = SKShapeNode(rectOf: CGSize(width: 5, height: 40), cornerRadius: 1)
        sword.fillColor = SKColor(red: 0.7, green: 0.7, blue: 0.75, alpha: 1)
        sword.position = CGPoint(x: -80, y: 25)
        sword.zRotation = CGFloat.pi / 8
        addChild(sword)

        // Enemy orcs
        for i in 0..<3 {
            let orc = SKShapeNode(rectOf: CGSize(width: 28, height: 36), cornerRadius: 3)
            orc.fillColor = .green
            orc.strokeColor = SKColor(red: 0, green: 0.7, blue: 0, alpha: 1)
            orc.position = CGPoint(x: 40 + i * 30, y: 15 + (i % 2) * 10)
            addChild(orc)

            let eye1 = SKShapeNode(circleOfRadius: 3)
            eye1.fillColor = .red
            eye1.strokeColor = .clear
            eye1.position = CGPoint(x: -5, y: 5)
            orc.addChild(eye1)

            let eye2 = SKShapeNode(circleOfRadius: 3)
            eye2.fillColor = .red
            eye2.strokeColor = .clear
            eye2.position = CGPoint(x: 5, y: 5)
            orc.addChild(eye2)

            // Idle animation
            let bob = SKAction.sequence([
                SKAction.moveBy(x: 0, y: 5, duration: Double.random(in: 0.8...1.2)),
                SKAction.moveBy(x: 0, y: -5, duration: Double.random(in: 0.8...1.2))
            ])
            orc.run(SKAction.repeatForever(bob))
        }

        // Play button
        let playButton = SKShapeNode(rectOf: CGSize(width: 200, height: 50), cornerRadius: 12)
        playButton.fillColor = SKColor(red: 0.2, green: 0.5, blue: 0.2, alpha: 1)
        playButton.strokeColor = SKColor(red: 0.3, green: 0.7, blue: 0.3, alpha: 1)
        playButton.lineWidth = 2
        playButton.position = CGPoint(x: 0, y: -80)
        playButton.name = "play"
        addChild(playButton)

        let playLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        playLabel.text = "DEFEND THE WALL"
        playLabel.fontSize = 20
        playLabel.fontColor = .white
        playLabel.verticalAlignmentMode = .center
        playLabel.name = "play"
        playButton.addChild(playLabel)

        // Pulse animation
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 0.8),
            SKAction.scale(to: 1.0, duration: 0.8)
        ])
        playButton.run(SKAction.repeatForever(pulse))

        // Description
        let descLabel = SKLabelNode(fontNamed: "Helvetica")
        descLabel.text = "Survive 50 waves of orc attacks!"
        descLabel.fontSize = 14
        descLabel.fontColor = SKColor(white: 0.5, alpha: 1)
        descLabel.position = CGPoint(x: 0, y: -120)
        addChild(descLabel)

        // Controls hint
        let controlsLabel = SKLabelNode(fontNamed: "Helvetica")
        controlsLabel.text = "Joystick to move | ATK to attack | FIX to repair wall"
        controlsLabel.fontSize = 11
        controlsLabel.fontColor = SKColor(white: 0.4, alpha: 1)
        controlsLabel.position = CGPoint(x: 0, y: -halfH + 60)
        addChild(controlsLabel)

        // Version
        let versionLabel = SKLabelNode(fontNamed: "Helvetica")
        versionLabel.text = "v1.0"
        versionLabel.fontSize = 10
        versionLabel.fontColor = SKColor(white: 0.3, alpha: 1)
        versionLabel.position = CGPoint(x: 0, y: -halfH + 40)
        addChild(versionLabel)

        // Decorative particles
        spawnBackgroundParticles()
    }

    func spawnBackgroundParticles() {
        let halfW = size.width / 2
        let halfH = size.height / 2

        // Floating embers/particles
        let emitterAction = SKAction.repeatForever(SKAction.sequence([
            SKAction.run { [weak self] in
                guard let self = self else { return }
                let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...2))
                particle.fillColor = SKColor(red: 1, green: CGFloat.random(in: 0.3...0.7), blue: 0, alpha: 0.6)
                particle.strokeColor = .clear
                particle.position = CGPoint(
                    x: CGFloat.random(in: -halfW...halfW),
                    y: -halfH
                )
                particle.zPosition = -1
                self.addChild(particle)

                let rise = SKAction.moveBy(x: CGFloat.random(in: -30...30), y: size.height + 20, duration: Double.random(in: 3...6))
                let fade = SKAction.fadeOut(withDuration: Double.random(in: 3...6))
                let remove = SKAction.removeFromParent()
                particle.run(SKAction.sequence([SKAction.group([rise, fade]), remove]))
            },
            SKAction.wait(forDuration: 0.3)
        ]))
        run(emitterAction)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        for node in nodes {
            if node.name == "play" {
                startGame()
                return
            }
        }
    }

    func startGame() {
        GameState.shared.reset()
        let gameScene = GameScene(size: self.size)
        gameScene.scaleMode = self.scaleMode
        view?.presentScene(gameScene, transition: SKTransition.fade(withDuration: 0.5))
    }
}
