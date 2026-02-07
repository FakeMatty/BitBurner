import SpriteKit

// MARK: - Soldier Types

enum SoldierType: String, CaseIterable {
    case footman = "Footman"
    case archer = "Archer"
    case knight = "Knight"
    case wizard = "Wizard"
    case shredder = "Shredder"
}

struct SoldierStats {
    let type: SoldierType
    let maxHP: CGFloat
    let damage: CGFloat
    let attackSpeed: TimeInterval
    let moveSpeed: CGFloat
    let attackRange: CGFloat
    let cost: Int
    let isRanged: Bool
    let color: SKColor
    let requiredBarracksTier: Int

    static func stats(for type: SoldierType) -> SoldierStats {
        switch type {
        case .footman:
            return SoldierStats(type: type, maxHP: 60, damage: 8, attackSpeed: 1.0,
                                moveSpeed: 50, attackRange: 35, cost: 50, isRanged: false,
                                color: SKColor(red: 0.4, green: 0.4, blue: 0.8, alpha: 1),
                                requiredBarracksTier: 1)
        case .archer:
            return SoldierStats(type: type, maxHP: 35, damage: 10, attackSpeed: 1.2,
                                moveSpeed: 55, attackRange: 200, cost: 100, isRanged: true,
                                color: SKColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1),
                                requiredBarracksTier: 2)
        case .knight:
            return SoldierStats(type: type, maxHP: 120, damage: 15, attackSpeed: 1.0,
                                moveSpeed: 40, attackRange: 40, cost: 200, isRanged: false,
                                color: SKColor(red: 0.7, green: 0.7, blue: 0.8, alpha: 1),
                                requiredBarracksTier: 3)
        case .wizard:
            return SoldierStats(type: type, maxHP: 40, damage: 25, attackSpeed: 2.0,
                                moveSpeed: 35, attackRange: 180, cost: 350, isRanged: true,
                                color: SKColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1),
                                requiredBarracksTier: 4)
        case .shredder:
            return SoldierStats(type: type, maxHP: 80, damage: 20, attackSpeed: 0.6,
                                moveSpeed: 65, attackRange: 35, cost: 300, isRanged: false,
                                color: SKColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1),
                                requiredBarracksTier: 4)
        }
    }
}

struct SoldierData {
    let type: SoldierType
    var hp: CGFloat
    let maxHP: CGFloat
}

// MARK: - Soldier Node

class SoldierNode: SKNode {
    let stats: SoldierStats
    var hp: CGFloat
    let body: SKShapeNode
    let healthBar: SKShapeNode
    let healthBarBG: SKShapeNode
    var attackCooldown: TimeInterval = 0
    var isDead: Bool = false
    var targetEnemy: EnemyNode?

    init(type: SoldierType) {
        let baseStats = SoldierStats.stats(for: type)
        let state = GameState.shared
        self.stats = SoldierStats(
            type: baseStats.type,
            maxHP: baseStats.maxHP * state.soldierHPMultiplier(),
            damage: baseStats.damage * state.soldierDamageMultiplier(),
            attackSpeed: baseStats.attackSpeed,
            moveSpeed: baseStats.moveSpeed,
            attackRange: baseStats.attackRange,
            cost: baseStats.cost,
            isRanged: baseStats.isRanged,
            color: baseStats.color,
            requiredBarracksTier: baseStats.requiredBarracksTier
        )
        self.hp = stats.maxHP

        // Body
        let size = CGSize(width: 20, height: 28)
        body = SKShapeNode(rectOf: size, cornerRadius: 3)
        body.fillColor = stats.color
        body.strokeColor = stats.color.withAlphaComponent(0.7)
        body.lineWidth = 1

        // Add small symbol for type
        let symbol = SKLabelNode(fontNamed: "Helvetica-Bold")
        symbol.fontSize = 10
        symbol.fontColor = .white
        symbol.verticalAlignmentMode = .center
        switch type {
        case .footman: symbol.text = "F"
        case .archer: symbol.text = "A"
        case .knight: symbol.text = "K"
        case .wizard: symbol.text = "W"
        case .shredder: symbol.text = "S"
        }
        body.addChild(symbol)

        // Health bar
        let barWidth: CGFloat = 24
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barWidth, height: 3))
        healthBarBG.fillColor = SKColor(red: 0.3, green: 0, blue: 0, alpha: 0.8)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: 18)

        healthBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: 3))
        healthBar.fillColor = .green
        healthBar.strokeColor = .clear
        healthBar.position = CGPoint(x: 0, y: 18)

        super.init()

        self.name = "soldier"
        addChild(body)
        addChild(healthBarBG)
        addChild(healthBar)

        // Physics body
        let physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody.categoryBitMask = PhysicsCategory.soldier
        physicsBody.contactTestBitMask = PhysicsCategory.enemyAttack
        physicsBody.collisionBitMask = PhysicsCategory.none
        physicsBody.affectedByGravity = false
        self.physicsBody = physicsBody
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func takeDamage(_ amount: CGFloat) {
        hp -= amount
        updateHealthBar()

        let flash = SKAction.sequence([
            SKAction.run { self.body.fillColor = .white },
            SKAction.wait(forDuration: 0.08),
            SKAction.run { self.body.fillColor = self.stats.color }
        ])
        body.run(flash)

        if hp <= 0 {
            die()
        }
    }

    func updateHealthBar() {
        let fraction = max(hp / stats.maxHP, 0)
        let barWidth: CGFloat = 24 * fraction
        healthBar.path = CGPath(rect: CGRect(x: -barWidth / 2, y: -1.5, width: barWidth, height: 3), transform: nil)

        if fraction > 0.5 {
            healthBar.fillColor = .green
        } else if fraction > 0.25 {
            healthBar.fillColor = .yellow
        } else {
            healthBar.fillColor = .red
        }
    }

    func die() {
        guard !isDead else { return }
        isDead = true

        let deathAction = SKAction.sequence([
            SKAction.group([
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.scale(to: 0.5, duration: 0.3)
            ]),
            SKAction.removeFromParent()
        ])
        self.run(deathAction)
    }

    func update(deltaTime: TimeInterval, enemies: [EnemyNode]) {
        guard !isDead else { return }
        attackCooldown = max(0, attackCooldown - deltaTime)

        // Find nearest enemy
        var nearestEnemy: EnemyNode?
        var nearestDist: CGFloat = .infinity
        for enemy in enemies where !enemy.isDead {
            let dist = hypot(enemy.position.x - position.x, enemy.position.y - position.y)
            if dist < nearestDist {
                nearestDist = dist
                nearestEnemy = enemy
            }
        }

        targetEnemy = nearestEnemy

        guard let target = nearestEnemy else { return }

        if nearestDist <= stats.attackRange {
            // Attack
            if attackCooldown <= 0 {
                attackCooldown = stats.attackSpeed
                if stats.isRanged {
                    fireProjectile(at: target)
                } else {
                    target.takeDamage(stats.damage)
                    target.knockbackVelocity = 5
                }
            }
        } else {
            // Move toward enemy
            let dx = target.position.x - position.x
            let dy = target.position.y - position.y
            let dist = hypot(dx, dy)
            if dist > 0 {
                let moveX = (dx / dist) * stats.moveSpeed * CGFloat(deltaTime)
                let moveY = (dy / dist) * stats.moveSpeed * CGFloat(deltaTime)
                position.x += moveX
                position.y += moveY
            }
        }
    }

    func fireProjectile(at target: EnemyNode) {
        guard let scene = self.scene else { return }

        let projectile = SKShapeNode(circleOfRadius: 3)
        projectile.fillColor = stats.type == .wizard ? .purple : .brown
        projectile.strokeColor = .clear
        projectile.position = self.position
        projectile.name = "soldierProjectile"

        let physicsBody = SKPhysicsBody(circleOfRadius: 3)
        physicsBody.categoryBitMask = PhysicsCategory.soldierAttack
        physicsBody.contactTestBitMask = PhysicsCategory.enemy
        physicsBody.collisionBitMask = PhysicsCategory.none
        physicsBody.affectedByGravity = false
        projectile.physicsBody = physicsBody

        scene.addChild(projectile)

        let dx = target.position.x - position.x
        let dy = target.position.y - position.y
        let duration: TimeInterval = 0.5

        let moveAction = SKAction.moveBy(x: dx, y: dy, duration: duration)
        let damage = SKAction.run {
            if !target.isDead {
                target.takeDamage(self.stats.damage)
            }
        }
        let remove = SKAction.removeFromParent()
        projectile.run(SKAction.sequence([moveAction, damage, remove]))
    }

    func regroupNearBarricade(barricadeX: CGFloat) {
        let targetX = barricadeX + CGFloat.random(in: 10...60)
        let targetY = position.y
        let moveAction = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: 0.5)
        run(moveAction)
    }
}
