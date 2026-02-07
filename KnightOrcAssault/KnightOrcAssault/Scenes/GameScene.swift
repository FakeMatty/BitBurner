import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    // Game objects
    var player: PlayerNode!
    var barricade: BarricadeNode!
    var hud: HUD!
    var joystick: VirtualJoystick!
    var attackButton: ActionButton!
    var repairButton: ActionButton!
    var potionButton: ActionButton!
    var switchWeaponButton: ActionButton!

    // Game state
    var waveManager = WaveManager()
    var enemies: [EnemyNode] = []
    var soldierNodes: [SoldierNode] = []
    var lastUpdateTime: TimeInterval = 0
    var betweenWaves: Bool = true
    var gameOver: Bool = false
    var victory: Bool = false
    var isRepairing: Bool = false

    // Ground reference
    var groundY: CGFloat = 0

    // Spawn area
    var spawnXMin: CGFloat = 0
    var spawnXMax: CGFloat = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.15, green: 0.2, blue: 0.15, alpha: 1)
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        let halfW = size.width / 2
        let halfH = size.height / 2
        groundY = -halfH + 60

        // Spawn area is off the left side
        spawnXMin = -halfW - 100
        spawnXMax = -halfW - 40

        setupBackground()
        setupBarricade()
        setupPlayer()
        setupControls()
        setupHUD()

        // Start first wave after a brief delay
        showShopAndStartWave()
    }

    // MARK: - Setup

    func setupBackground() {
        let halfW = size.width / 2
        let halfH = size.height / 2

        // Sky gradient (simple layered rects)
        let sky = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height / 2))
        sky.fillColor = SKColor(red: 0.2, green: 0.25, blue: 0.4, alpha: 1)
        sky.strokeColor = .clear
        sky.position = CGPoint(x: 0, y: halfH / 2)
        sky.zPosition = -10
        addChild(sky)

        // Ground
        let ground = SKShapeNode(rectOf: CGSize(width: size.width, height: 120))
        ground.fillColor = SKColor(red: 0.25, green: 0.35, blue: 0.2, alpha: 1)
        ground.strokeColor = .clear
        ground.position = CGPoint(x: 0, y: -halfH + 60)
        ground.zPosition = -5
        addChild(ground)

        // Dirt layer
        let dirt = SKShapeNode(rectOf: CGSize(width: size.width, height: 40))
        dirt.fillColor = SKColor(red: 0.35, green: 0.25, blue: 0.15, alpha: 1)
        dirt.strokeColor = .clear
        dirt.position = CGPoint(x: 0, y: -halfH + 20)
        dirt.zPosition = -4
        addChild(dirt)

        // Distant mountains
        let mountainPath = CGMutablePath()
        mountainPath.move(to: CGPoint(x: -halfW, y: 0))
        var x: CGFloat = -halfW
        while x < halfW {
            let peakHeight = CGFloat.random(in: 40...80)
            mountainPath.addLine(to: CGPoint(x: x + 30, y: peakHeight))
            mountainPath.addLine(to: CGPoint(x: x + 60, y: CGFloat.random(in: 10...30)))
            x += 60
        }
        mountainPath.addLine(to: CGPoint(x: halfW, y: 0))
        mountainPath.closeSubpath()

        let mountains = SKShapeNode(path: mountainPath)
        mountains.fillColor = SKColor(red: 0.15, green: 0.18, blue: 0.12, alpha: 1)
        mountains.strokeColor = .clear
        mountains.zPosition = -8
        addChild(mountains)

        // Stars in sky
        for _ in 0..<30 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.5...1.5))
            star.fillColor = SKColor(white: 1, alpha: CGFloat.random(in: 0.3...0.8))
            star.strokeColor = .clear
            star.position = CGPoint(x: CGFloat.random(in: -halfW...halfW),
                                    y: CGFloat.random(in: 20...halfH - 10))
            star.zPosition = -9
            addChild(star)

            // Twinkle
            let twinkle = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.2, duration: Double.random(in: 1...3)),
                SKAction.fadeAlpha(to: 0.8, duration: Double.random(in: 1...3))
            ])
            star.run(SKAction.repeatForever(twinkle))
        }
    }

    func setupBarricade() {
        let halfW = size.width / 2
        let wallHeight = size.height - 120
        barricade = BarricadeNode(height: wallHeight)
        barricade.position = CGPoint(x: halfW - 60, y: 0)
        barricade.zPosition = 5
        addChild(barricade)
    }

    func setupPlayer() {
        let halfW = size.width / 2
        player = PlayerNode()
        player.position = CGPoint(x: halfW - 100, y: 0)
        player.zPosition = 10
        addChild(player)
        player.updateWeaponAppearance()
        player.updateArmorAppearance()
    }

    func setupControls() {
        let halfW = size.width / 2
        let halfH = size.height / 2

        // Virtual joystick - bottom left
        joystick = VirtualJoystick(baseRadius: 45, thumbRadius: 20)
        joystick.position = CGPoint(x: -halfW + 80, y: -halfH + 100)
        addChild(joystick)

        // Attack button - bottom right
        attackButton = ActionButton(radius: 32, text: "ATK", color: .red)
        attackButton.position = CGPoint(x: halfW - 70, y: -halfH + 90)
        addChild(attackButton)

        // Repair button - above attack
        repairButton = ActionButton(radius: 24, text: "FIX", color: SKColor(red: 0.5, green: 0.3, blue: 0.15, alpha: 1))
        repairButton.position = CGPoint(x: halfW - 130, y: -halfH + 90)
        addChild(repairButton)

        // Potion button
        potionButton = ActionButton(radius: 24, text: "POT", color: .green)
        potionButton.position = CGPoint(x: halfW - 70, y: -halfH + 160)
        addChild(potionButton)

        // Weapon switch
        switchWeaponButton = ActionButton(radius: 22, text: "WPN", color: .gray)
        switchWeaponButton.position = CGPoint(x: halfW - 130, y: -halfH + 160)
        addChild(switchWeaponButton)
    }

    func setupHUD() {
        hud = HUD()
        hud.layout(for: size)
        addChild(hud)
    }

    // MARK: - Wave Management

    func showShopAndStartWave() {
        let state = GameState.shared
        state.currentWave += 1

        if state.currentWave > 50 {
            showVictory()
            return
        }

        // Transition to shop scene between waves (skip for wave 1)
        if state.currentWave > 1 {
            let shopScene = ShopScene(size: self.size)
            shopScene.scaleMode = self.scaleMode
            shopScene.onDismiss = { [weak self] in
                self?.beginWave()
            }
            view?.presentScene(shopScene, transition: SKTransition.push(with: .left, duration: 0.3))
        } else {
            beginWave()
        }
    }

    func beginWave() {
        let state = GameState.shared
        betweenWaves = false
        waveManager.startWave(state.currentWave)
        hud.showWaveAnnouncement(state.currentWave)
        hud.update()
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !gameOver else {
            // Restart game on tap after game over
            restartGame()
            return
        }

        for touch in touches {
            // Check joystick
            joystick.beginTracking(touch: touch, in: self)

            // Check buttons
            if attackButton.checkPress(touch: touch, in: self) {
                player.performAttack()
            }
            if repairButton.checkPress(touch: touch, in: self) {
                isRepairing = true
            }
            if potionButton.checkPress(touch: touch, in: self) {
                useNextPotion()
            }
            if switchWeaponButton.checkPress(touch: touch, in: self) {
                switchWeapon()
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            joystick.continueTracking(touch: touch, in: self)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            joystick.endTracking(touch: touch)
            attackButton.checkRelease(touch: touch)
            if repairButton.trackedTouch === touch {
                isRepairing = false
                repairButton.checkRelease(touch: touch)
            }
            potionButton.checkRelease(touch: touch)
            switchWeaponButton.checkRelease(touch: touch)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    // MARK: - Actions

    func useNextPotion() {
        let state = GameState.shared
        // Try healing first if health is low, then fury, then stoneskin
        if state.playerHP < state.playerMaxHP * 0.7 {
            if state.usePotion(.healing) { return }
        }
        if state.usePotion(.fury) { return }
        if state.usePotion(.stoneskin) { return }
        _ = state.usePotion(.healing)
    }

    func switchWeapon() {
        let state = GameState.shared
        let owned = Array(state.ownedWeapons).sorted { $0.rawValue < $1.rawValue }
        guard owned.count > 1 else { return }

        if let currentIdx = owned.firstIndex(of: state.equippedWeapon) {
            let nextIdx = (currentIdx + 1) % owned.count
            state.equippedWeapon = owned[nextIdx]
        }
        player.updateWeaponAppearance()
    }

    // MARK: - Game Loop

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let dt = min(currentTime - lastUpdateTime, 1.0 / 30.0)
        lastUpdateTime = currentTime

        guard !gameOver else { return }

        let state = GameState.shared

        // Update buffs
        state.updateBuffs(deltaTime: dt)

        // Update player
        if joystick.isActive {
            player.moveDirection = CGPoint(
                x: joystick.direction.x * joystick.magnitude,
                y: joystick.direction.y * joystick.magnitude
            )
        } else {
            player.moveDirection = .zero
        }
        player.update(deltaTime: dt)

        // Continuous attack while button held
        if attackButton.isPressed {
            player.performAttack()
        }

        // Repair barricade while button held and near it
        if isRepairing {
            let distToBarricade = abs(player.position.x - barricade.position.x)
            if distToBarricade < 60 {
                barricade.repair(amount: 20 * CGFloat(dt))
            }
        }

        // Spawn enemies
        if !betweenWaves {
            if let enemyType = waveManager.update(deltaTime: dt) {
                spawnEnemy(type: enemyType)
            }
        }

        // Update enemies
        updateEnemies(deltaTime: dt)

        // Update soldiers
        for soldier in soldierNodes where !soldier.isDead {
            soldier.update(deltaTime: dt, enemies: enemies)
        }
        soldierNodes.removeAll { $0.isDead && $0.parent == nil }

        // Check melee hits (player attacks)
        if player.isAttacking && !state.currentWeapon.isRanged {
            checkMeleeHits()
        }

        // Update HUD
        hud.update()
        hud.updateEnemyCount(waveManager.enemiesRemaining, total: waveManager.totalEnemiesInWave)

        // Check wave completion
        if waveManager.waveComplete && !betweenWaves {
            betweenWaves = true
            // Brief delay before shop
            run(SKAction.sequence([
                SKAction.wait(forDuration: 1.5),
                SKAction.run { [weak self] in self?.showShopAndStartWave() }
            ]))
        }

        // Check player death
        if state.playerHP <= 0 {
            showGameOver()
        }

        // Clean up dead enemies
        enemies.removeAll { $0.isDead && $0.parent == nil }
    }

    // MARK: - Enemy Management

    func spawnEnemy(type: EnemyType) {
        let halfH = size.height / 2
        let mult = waveManager.currentWaveDefinition.difficultyMultiplier

        let enemy = EnemyNode(type: type, waveMultiplier: mult)
        let spawnX = CGFloat.random(in: spawnXMin...spawnXMax)
        let spawnY = CGFloat.random(in: (groundY + 20)...(halfH - 60))
        enemy.position = CGPoint(x: spawnX, y: spawnY)
        enemy.zPosition = 8
        addChild(enemy)
        enemies.append(enemy)
    }

    func updateEnemies(deltaTime: TimeInterval) {
        let state = GameState.shared

        for enemy in enemies where !enemy.isDead {
            enemy.update(deltaTime: deltaTime)

            // Determine target: barricade or player (if barricade destroyed)
            let targetX: CGFloat
            if barricade.isDestroyed {
                targetX = player.position.x
            } else {
                targetX = barricade.position.x - barricade.wallWidth / 2
            }

            let distToTarget = abs(enemy.position.x - targetX)

            if distToTarget <= enemy.stats.attackRange {
                // Attack target
                if enemy.attackCooldown <= 0 {
                    enemy.attackCooldown = enemy.stats.attackSpeed

                    if barricade.isDestroyed {
                        // Attack player directly
                        let distToPlayer = hypot(enemy.position.x - player.position.x,
                                                  enemy.position.y - player.position.y)
                        if distToPlayer <= enemy.stats.attackRange + 30 {
                            player.takeDamage(enemy.stats.damage)
                        }
                    } else {
                        barricade.takeDamage(enemy.stats.damage)
                    }

                    // Ranged enemies shoot projectiles (visual)
                    if enemy.stats.isRanged {
                        fireEnemyProjectile(from: enemy)
                    }
                }
            } else {
                // Move toward target
                let moveDir: CGFloat = targetX > enemy.position.x ? 1 : -1
                enemy.position.x += moveDir * enemy.stats.moveSpeed * CGFloat(deltaTime)

                // Also drift toward player's Y for variety
                let yDiff = player.position.y - enemy.position.y
                if abs(yDiff) > 5 {
                    let yDir: CGFloat = yDiff > 0 ? 1 : -1
                    enemy.position.y += yDir * enemy.stats.moveSpeed * 0.3 * CGFloat(deltaTime)
                }
            }

            // Check if enemy is near player for melee damage (if barricade destroyed)
            if barricade.isDestroyed {
                let distToPlayer = hypot(enemy.position.x - player.position.x,
                                          enemy.position.y - player.position.y)
                if distToPlayer < 40 && enemy.attackCooldown <= 0 && !enemy.stats.isRanged {
                    enemy.attackCooldown = enemy.stats.attackSpeed
                    player.takeDamage(enemy.stats.damage)
                }
            }

            // Check if enemy attacks nearby soldiers
            for soldier in soldierNodes where !soldier.isDead {
                let distToSoldier = hypot(enemy.position.x - soldier.position.x,
                                           enemy.position.y - soldier.position.y)
                if distToSoldier < enemy.stats.attackRange && enemy.attackCooldown <= 0 {
                    enemy.attackCooldown = enemy.stats.attackSpeed
                    soldier.takeDamage(enemy.stats.damage)
                }
            }
        }
    }

    func fireEnemyProjectile(from enemy: EnemyNode) {
        let projectile = SKShapeNode(circleOfRadius: 4)
        projectile.fillColor = enemy.stats.type == .orcWizard ? .purple : .orange
        projectile.strokeColor = .clear
        projectile.position = enemy.position
        projectile.zPosition = 9
        addChild(projectile)

        let targetPos: CGPoint
        if barricade.isDestroyed {
            targetPos = player.position
        } else {
            targetPos = barricade.position
        }

        let dx = targetPos.x - enemy.position.x
        let dy = targetPos.y - enemy.position.y
        let duration: TimeInterval = 0.6

        let moveAction = SKAction.moveBy(x: dx, y: dy, duration: duration)
        let remove = SKAction.removeFromParent()
        projectile.run(SKAction.sequence([moveAction, remove]))
    }

    func checkMeleeHits() {
        let state = GameState.shared
        let weapon = state.currentWeapon
        let attackRange = weapon.range + CGFloat(state.skillRank("cleave")) * weapon.range * 0.15

        for enemy in enemies where !enemy.isDead {
            let dist = hypot(enemy.position.x - player.position.x,
                             enemy.position.y - player.position.y)
            if dist <= attackRange {
                let damage = state.calculatePlayerDamage()
                enemy.takeDamage(damage)
                enemy.knockbackVelocity = -weapon.knockback

                if enemy.isDead {
                    waveManager.enemyKilled()
                }
            }
        }
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let nodeA = contact.bodyA.node
        let nodeB = contact.bodyB.node

        // Player projectile hits enemy
        if (contact.bodyA.categoryBitMask == PhysicsCategory.playerAttack &&
            contact.bodyB.categoryBitMask == PhysicsCategory.enemy) {
            if let enemy = nodeB as? EnemyNode, !enemy.isDead {
                let damage = GameState.shared.calculatePlayerDamage()
                enemy.takeDamage(damage)
                nodeA?.removeFromParent()
                if enemy.isDead {
                    waveManager.enemyKilled()
                }
            }
        } else if (contact.bodyB.categoryBitMask == PhysicsCategory.playerAttack &&
                   contact.bodyA.categoryBitMask == PhysicsCategory.enemy) {
            if let enemy = nodeA as? EnemyNode, !enemy.isDead {
                let damage = GameState.shared.calculatePlayerDamage()
                enemy.takeDamage(damage)
                nodeB?.removeFromParent()
                if enemy.isDead {
                    waveManager.enemyKilled()
                }
            }
        }

        // Soldier projectile hits enemy
        if (contact.bodyA.categoryBitMask == PhysicsCategory.soldierAttack &&
            contact.bodyB.categoryBitMask == PhysicsCategory.enemy) {
            if let enemy = nodeB as? EnemyNode, !enemy.isDead {
                nodeA?.removeFromParent()
                if enemy.isDead {
                    waveManager.enemyKilled()
                }
            }
        } else if (contact.bodyB.categoryBitMask == PhysicsCategory.soldierAttack &&
                   contact.bodyA.categoryBitMask == PhysicsCategory.enemy) {
            if let enemy = nodeA as? EnemyNode, !enemy.isDead {
                nodeB?.removeFromParent()
                if enemy.isDead {
                    waveManager.enemyKilled()
                }
            }
        }
    }

    // MARK: - Game Over / Victory

    func showGameOver() {
        gameOver = true

        let overlay = SKShapeNode(rectOf: size)
        overlay.fillColor = SKColor(red: 0, green: 0, blue: 0, alpha: 0.7)
        overlay.strokeColor = .clear
        overlay.zPosition = 2000
        addChild(overlay)

        let gameOverLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        gameOverLabel.text = "DEFEAT"
        gameOverLabel.fontSize = 42
        gameOverLabel.fontColor = .red
        gameOverLabel.position = CGPoint(x: 0, y: 30)
        gameOverLabel.zPosition = 2001
        addChild(gameOverLabel)

        let statsLabel = SKLabelNode(fontNamed: "Helvetica")
        let state = GameState.shared
        statsLabel.text = "Wave \(state.currentWave) | Level \(state.playerLevel) | Gold Earned: \(state.totalGoldEarned)"
        statsLabel.fontSize = 16
        statsLabel.fontColor = .white
        statsLabel.position = CGPoint(x: 0, y: -10)
        statsLabel.zPosition = 2001
        addChild(statsLabel)

        let tapLabel = SKLabelNode(fontNamed: "Helvetica")
        tapLabel.text = "Tap to restart"
        tapLabel.fontSize = 18
        tapLabel.fontColor = SKColor(white: 0.7, alpha: 1)
        tapLabel.position = CGPoint(x: 0, y: -40)
        tapLabel.zPosition = 2001
        addChild(tapLabel)

        let blink = SKAction.repeatForever(SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.5),
            SKAction.fadeAlpha(to: 1.0, duration: 0.5)
        ]))
        tapLabel.run(blink)
    }

    func showVictory() {
        gameOver = true
        victory = true

        let overlay = SKShapeNode(rectOf: size)
        overlay.fillColor = SKColor(red: 0, green: 0, blue: 0, alpha: 0.7)
        overlay.strokeColor = .clear
        overlay.zPosition = 2000
        addChild(overlay)

        let victoryLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        victoryLabel.text = "VICTORY!"
        victoryLabel.fontSize = 42
        victoryLabel.fontColor = SKColor(red: 1, green: 0.85, blue: 0, alpha: 1)
        victoryLabel.position = CGPoint(x: 0, y: 30)
        victoryLabel.zPosition = 2001
        addChild(victoryLabel)

        let statsLabel = SKLabelNode(fontNamed: "Helvetica")
        let state = GameState.shared
        statsLabel.text = "Level \(state.playerLevel) | Gold Earned: \(state.totalGoldEarned)"
        statsLabel.fontSize = 16
        statsLabel.fontColor = .white
        statsLabel.position = CGPoint(x: 0, y: -10)
        statsLabel.zPosition = 2001
        addChild(statsLabel)

        let tapLabel = SKLabelNode(fontNamed: "Helvetica")
        tapLabel.text = "Tap to play again"
        tapLabel.fontSize = 18
        tapLabel.fontColor = SKColor(white: 0.7, alpha: 1)
        tapLabel.position = CGPoint(x: 0, y: -40)
        tapLabel.zPosition = 2001
        addChild(tapLabel)
    }

    func restartGame() {
        GameState.shared.reset()
        let newScene = MainMenuScene(size: size)
        newScene.scaleMode = scaleMode
        view?.presentScene(newScene, transition: SKTransition.fade(withDuration: 0.5))
    }

    // MARK: - Soldier Spawning (called from shop)

    func spawnSoldiers() {
        let state = GameState.shared
        let halfW = size.width / 2

        // Remove old soldiers
        for soldier in soldierNodes { soldier.removeFromParent() }
        soldierNodes.removeAll()

        for data in state.soldiers {
            let soldier = SoldierNode(type: data.type)
            let xPos = halfW - CGFloat.random(in: 80...160)
            let yPos = CGFloat.random(in: (groundY + 20)...(size.height / 2 - 60))
            soldier.position = CGPoint(x: xPos, y: yPos)
            soldier.zPosition = 9
            addChild(soldier)
            soldierNodes.append(soldier)
        }
    }
}
