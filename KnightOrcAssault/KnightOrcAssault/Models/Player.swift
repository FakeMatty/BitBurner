import SpriteKit

class PlayerNode: SKNode {
    let body: SKShapeNode
    let helmetNode: SKShapeNode
    let weaponNode: SKShapeNode
    let healthBar: SKShapeNode
    let healthBarBG: SKShapeNode

    var attackCooldown: TimeInterval = 0
    var isAttacking: Bool = false
    var facingRight: Bool = false // Player faces left toward enemies by default
    var moveDirection: CGPoint = .zero

    init() {
        // Knight body - larger rectangle with armor look
        body = SKShapeNode(rectOf: CGSize(width: 28, height: 40), cornerRadius: 4)
        body.fillColor = SKColor(red: 0.3, green: 0.3, blue: 0.8, alpha: 1)
        body.strokeColor = SKColor(red: 0.5, green: 0.5, blue: 0.9, alpha: 1)
        body.lineWidth = 2

        // Helmet
        helmetNode = SKShapeNode(rectOf: CGSize(width: 22, height: 14), cornerRadius: 3)
        helmetNode.fillColor = SKColor(red: 0.6, green: 0.6, blue: 0.7, alpha: 1)
        helmetNode.strokeColor = SKColor(red: 0.7, green: 0.7, blue: 0.8, alpha: 1)
        helmetNode.position = CGPoint(x: 0, y: 22)

        // Visor slit
        let visor = SKShapeNode(rectOf: CGSize(width: 14, height: 3))
        visor.fillColor = .black
        visor.strokeColor = .clear
        visor.position = CGPoint(x: 0, y: -1)
        helmetNode.addChild(visor)

        // Weapon
        weaponNode = SKShapeNode(rectOf: CGSize(width: 4, height: 30), cornerRadius: 1)
        weaponNode.fillColor = SKColor(red: 0.7, green: 0.7, blue: 0.75, alpha: 1)
        weaponNode.strokeColor = SKColor(red: 0.8, green: 0.8, blue: 0.85, alpha: 1)
        weaponNode.position = CGPoint(x: -20, y: 5)

        // Cross-guard
        let crossGuard = SKShapeNode(rectOf: CGSize(width: 12, height: 3))
        crossGuard.fillColor = SKColor(red: 0.5, green: 0.4, blue: 0.2, alpha: 1)
        crossGuard.strokeColor = .clear
        crossGuard.position = CGPoint(x: 0, y: -12)
        weaponNode.addChild(crossGuard)

        // Health bar
        let barWidth: CGFloat = 36
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barWidth, height: 5))
        healthBarBG.fillColor = SKColor(red: 0.2, green: 0, blue: 0, alpha: 0.8)
        healthBarBG.strokeColor = .black
        healthBarBG.lineWidth = 0.5
        healthBarBG.position = CGPoint(x: 0, y: 36)

        healthBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: 5))
        healthBar.fillColor = .green
        healthBar.strokeColor = .clear
        healthBar.position = CGPoint(x: 0, y: 36)

        super.init()

        self.name = "player"
        addChild(body)
        addChild(helmetNode)
        addChild(weaponNode)
        addChild(healthBarBG)
        addChild(healthBar)

        // Physics body
        let physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 28, height: 40))
        physicsBody.categoryBitMask = PhysicsCategory.player
        physicsBody.contactTestBitMask = PhysicsCategory.enemy | PhysicsCategory.enemyAttack
        physicsBody.collisionBitMask = PhysicsCategory.none
        physicsBody.affectedByGravity = false
        self.physicsBody = physicsBody
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func updateHealthBar() {
        let state = GameState.shared
        let fraction = max(state.playerHP / state.playerMaxHP, 0)
        let barWidth: CGFloat = 36 * fraction
        healthBar.path = CGPath(rect: CGRect(x: -barWidth / 2, y: -2.5, width: barWidth, height: 5), transform: nil)

        if fraction > 0.6 {
            healthBar.fillColor = .green
        } else if fraction > 0.3 {
            healthBar.fillColor = .yellow
        } else {
            healthBar.fillColor = .red
        }
    }

    func updateWeaponAppearance() {
        let weapon = GameState.shared.currentWeapon
        let size: CGSize
        let color: SKColor

        switch weapon.type {
        case .shortsword:
            size = CGSize(width: 4, height: 26)
            color = SKColor(red: 0.7, green: 0.7, blue: 0.75, alpha: 1)
        case .longsword:
            size = CGSize(width: 4, height: 34)
            color = SKColor(red: 0.75, green: 0.75, blue: 0.8, alpha: 1)
        case .battleAxe:
            size = CGSize(width: 8, height: 30)
            color = SKColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1)
        case .warFlail:
            size = CGSize(width: 6, height: 28)
            color = SKColor(red: 0.4, green: 0.4, blue: 0.45, alpha: 1)
        case .warMaul:
            size = CGSize(width: 10, height: 32)
            color = SKColor(red: 0.45, green: 0.45, blue: 0.5, alpha: 1)
        case .crossbow:
            size = CGSize(width: 8, height: 20)
            color = SKColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1)
        case .orcbane:
            size = CGSize(width: 5, height: 36)
            color = SKColor(red: 0.9, green: 0.8, blue: 0.3, alpha: 1)
        }

        weaponNode.path = CGPath(roundedRect: CGRect(x: -size.width/2, y: -size.height/2,
                                                      width: size.width, height: size.height),
                                  cornerWidth: 1, cornerHeight: 1, transform: nil)
        weaponNode.fillColor = color
    }

    func updateArmorAppearance() {
        let armor = GameState.shared.currentArmor
        switch armor.type {
        case .none:
            body.fillColor = SKColor(red: 0.3, green: 0.3, blue: 0.8, alpha: 1)
        case .leather:
            body.fillColor = SKColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1)
        case .chainMail:
            body.fillColor = SKColor(red: 0.55, green: 0.55, blue: 0.6, alpha: 1)
        case .fullPlate:
            body.fillColor = SKColor(red: 0.6, green: 0.6, blue: 0.65, alpha: 1)
        case .adamantine:
            body.fillColor = SKColor(red: 0.4, green: 0.5, blue: 0.7, alpha: 1)
        }
    }

    func performAttack() {
        guard !isAttacking && attackCooldown <= 0 else { return }
        isAttacking = true
        attackCooldown = GameState.shared.calculateAttackSpeed()

        let weapon = GameState.shared.currentWeapon

        if weapon.isRanged {
            // Ranged attack - fire projectile
            fireProjectile()
        } else {
            // Melee attack - swing animation
            let swingAngle: CGFloat = facingRight ? -CGFloat.pi / 3 : CGFloat.pi / 3
            let swing = SKAction.sequence([
                SKAction.rotate(byAngle: swingAngle, duration: 0.1),
                SKAction.rotate(byAngle: -swingAngle, duration: 0.15),
                SKAction.run { self.isAttacking = false }
            ])
            weaponNode.run(swing)
        }
    }

    func fireProjectile() {
        guard let scene = self.scene else {
            isAttacking = false
            return
        }

        let bolt = SKShapeNode(rectOf: CGSize(width: 12, height: 3))
        bolt.fillColor = SKColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1)
        bolt.strokeColor = .clear
        bolt.position = CGPoint(x: position.x - 20, y: position.y + 5)
        bolt.name = "playerProjectile"

        let physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 12, height: 3))
        physicsBody.categoryBitMask = PhysicsCategory.playerAttack
        physicsBody.contactTestBitMask = PhysicsCategory.enemy
        physicsBody.collisionBitMask = PhysicsCategory.none
        physicsBody.affectedByGravity = false
        bolt.physicsBody = physicsBody

        scene.addChild(bolt)

        let moveAction = SKAction.moveBy(x: -400, y: 0, duration: 0.8)
        let remove = SKAction.removeFromParent()
        bolt.run(SKAction.sequence([moveAction, remove]))

        isAttacking = false
    }

    func takeDamage(_ rawDamage: CGFloat) {
        let state = GameState.shared

        // Check shield block
        if CGFloat.random(in: 0...1) < state.calculateBlockChance() {
            // Blocked!
            showFloatingText("BLOCK!", color: .cyan)
            return
        }

        // Apply damage reduction
        let reduction = state.calculateDamageReduction()
        let finalDamage = rawDamage * (1.0 - reduction)

        state.playerHP -= finalDamage
        updateHealthBar()

        // Hit flash
        let flash = SKAction.sequence([
            SKAction.run { self.body.fillColor = .red },
            SKAction.wait(forDuration: 0.1),
            SKAction.run { self.updateArmorAppearance() }
        ])
        body.run(flash)

        showFloatingText("-\(Int(finalDamage))", color: .red)
    }

    func showFloatingText(_ text: String, color: SKColor) {
        let label = SKLabelNode(fontNamed: "Helvetica-Bold")
        label.text = text
        label.fontSize = 14
        label.fontColor = color
        label.position = CGPoint(x: 0, y: 40)
        addChild(label)

        let rise = SKAction.moveBy(x: 0, y: 30, duration: 0.8)
        let fade = SKAction.fadeOut(withDuration: 0.8)
        let remove = SKAction.removeFromParent()
        label.run(SKAction.sequence([SKAction.group([rise, fade]), remove]))
    }

    func update(deltaTime: TimeInterval) {
        attackCooldown = max(0, attackCooldown - deltaTime)

        let state = GameState.shared
        let speed = state.calculateMoveSpeed()

        // Move player
        if moveDirection != .zero {
            let dx = moveDirection.x * speed * CGFloat(deltaTime)
            let dy = moveDirection.y * speed * CGFloat(deltaTime)
            position.x += dx
            position.y += dy

            // Clamp to scene bounds
            if let scene = self.scene {
                let halfW = scene.size.width / 2
                let halfH = scene.size.height / 2
                position.x = max(-halfW + 30, min(halfW - 30, position.x))
                position.y = max(-halfH + 80, min(halfH - 30, position.y))
            }

            // Update facing
            if moveDirection.x > 0 { facingRight = true }
            if moveDirection.x < 0 { facingRight = false }
        }
    }
}
