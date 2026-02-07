import SpriteKit

// MARK: - Enemy Types

enum EnemyType: String {
    case orcGrunt = "Orc Grunt"
    case goblinBomber = "Goblin Bomber"
    case orcRaider = "Orc Raider"
    case orcSoldier = "Orc Soldier"
    case ogre = "Ogre"
    case orcWizard = "Orc Wizard"
    case ogreSoldier = "Ogre Soldier"
    case orcTitan = "Orc Titan"
}

struct EnemyStats {
    let type: EnemyType
    let maxHP: CGFloat
    let damage: CGFloat
    let attackSpeed: TimeInterval
    let moveSpeed: CGFloat
    let attackRange: CGFloat
    let goldReward: Int
    let xpReward: Int
    let size: CGSize
    let color: SKColor
    let isRanged: Bool
    let isBoss: Bool

    static func stats(for type: EnemyType) -> EnemyStats {
        switch type {
        case .orcGrunt:
            return EnemyStats(type: type, maxHP: 30, damage: 5, attackSpeed: 1.0,
                              moveSpeed: 60, attackRange: 35, goldReward: 5, xpReward: 8,
                              size: CGSize(width: 24, height: 32), color: .green,
                              isRanged: false, isBoss: false)
        case .goblinBomber:
            return EnemyStats(type: type, maxHP: 20, damage: 12, attackSpeed: 2.0,
                              moveSpeed: 80, attackRange: 120, goldReward: 8, xpReward: 12,
                              size: CGSize(width: 18, height: 24), color: .yellow,
                              isRanged: true, isBoss: false)
        case .orcRaider:
            return EnemyStats(type: type, maxHP: 50, damage: 10, attackSpeed: 0.9,
                              moveSpeed: 75, attackRange: 40, goldReward: 10, xpReward: 15,
                              size: CGSize(width: 26, height: 34), color: SKColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1),
                              isRanged: false, isBoss: false)
        case .orcSoldier:
            return EnemyStats(type: type, maxHP: 80, damage: 14, attackSpeed: 1.0,
                              moveSpeed: 55, attackRange: 38, goldReward: 15, xpReward: 20,
                              size: CGSize(width: 28, height: 36), color: SKColor(red: 0.1, green: 0.5, blue: 0.1, alpha: 1),
                              isRanged: false, isBoss: false)
        case .ogre:
            return EnemyStats(type: type, maxHP: 150, damage: 22, attackSpeed: 1.5,
                              moveSpeed: 35, attackRange: 45, goldReward: 25, xpReward: 35,
                              size: CGSize(width: 40, height: 48), color: SKColor(red: 0.5, green: 0.4, blue: 0.2, alpha: 1),
                              isRanged: false, isBoss: false)
        case .orcWizard:
            return EnemyStats(type: type, maxHP: 45, damage: 18, attackSpeed: 1.8,
                              moveSpeed: 45, attackRange: 180, goldReward: 20, xpReward: 30,
                              size: CGSize(width: 24, height: 34), color: .purple,
                              isRanged: true, isBoss: false)
        case .ogreSoldier:
            return EnemyStats(type: type, maxHP: 250, damage: 30, attackSpeed: 1.3,
                              moveSpeed: 40, attackRange: 48, goldReward: 40, xpReward: 50,
                              size: CGSize(width: 44, height: 52), color: SKColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 1),
                              isRanged: false, isBoss: false)
        case .orcTitan:
            return EnemyStats(type: type, maxHP: 2000, damage: 50, attackSpeed: 2.0,
                              moveSpeed: 25, attackRange: 60, goldReward: 500, xpReward: 500,
                              size: CGSize(width: 64, height: 80), color: .red,
                              isRanged: false, isBoss: true)
        }
    }
}

// MARK: - Enemy Node

class EnemyNode: SKNode {
    let stats: EnemyStats
    var hp: CGFloat
    let body: SKShapeNode
    let healthBar: SKShapeNode
    let healthBarBG: SKShapeNode
    var attackCooldown: TimeInterval = 0
    var target: SKNode?
    var isAttacking: Bool = false
    var isDead: Bool = false
    var knockbackVelocity: CGFloat = 0

    init(type: EnemyType, waveMultiplier: CGFloat = 1.0) {
        let baseStats = EnemyStats.stats(for: type)
        // Scale HP and damage with wave progression
        self.stats = EnemyStats(
            type: baseStats.type,
            maxHP: baseStats.maxHP * waveMultiplier,
            damage: baseStats.damage * waveMultiplier,
            attackSpeed: baseStats.attackSpeed,
            moveSpeed: baseStats.moveSpeed,
            attackRange: baseStats.attackRange,
            goldReward: Int(CGFloat(baseStats.goldReward) * waveMultiplier),
            xpReward: Int(CGFloat(baseStats.xpReward) * waveMultiplier),
            size: baseStats.size,
            color: baseStats.color,
            isRanged: baseStats.isRanged,
            isBoss: baseStats.isBoss
        )
        self.hp = stats.maxHP

        // Body
        body = SKShapeNode(rectOf: stats.size, cornerRadius: 3)
        body.fillColor = stats.color
        body.strokeColor = stats.color.withAlphaComponent(0.8)
        body.lineWidth = 1

        // Add eyes
        let eyeSize: CGFloat = stats.isBoss ? 6 : 3
        let leftEye = SKShapeNode(circleOfRadius: eyeSize)
        leftEye.fillColor = .red
        leftEye.strokeColor = .clear
        leftEye.position = CGPoint(x: -stats.size.width * 0.2, y: stats.size.height * 0.15)
        body.addChild(leftEye)

        let rightEye = SKShapeNode(circleOfRadius: eyeSize)
        rightEye.fillColor = .red
        rightEye.strokeColor = .clear
        rightEye.position = CGPoint(x: stats.size.width * 0.2, y: stats.size.height * 0.15)
        body.addChild(rightEye)

        // Health bar background
        let barWidth = stats.size.width + 4
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barWidth, height: 4))
        healthBarBG.fillColor = SKColor(red: 0.3, green: 0, blue: 0, alpha: 0.8)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: stats.size.height / 2 + 6)

        healthBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: 4))
        healthBar.fillColor = .red
        healthBar.strokeColor = .clear
        healthBar.position = CGPoint(x: 0, y: stats.size.height / 2 + 6)

        super.init()

        self.name = "enemy"
        addChild(body)
        addChild(healthBarBG)
        addChild(healthBar)

        // Physics body
        let physicsBody = SKPhysicsBody(rectangleOf: stats.size)
        physicsBody.categoryBitMask = PhysicsCategory.enemy
        physicsBody.contactTestBitMask = PhysicsCategory.playerAttack | PhysicsCategory.soldierAttack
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

        // Flash white on hit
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
        let barWidth = (stats.size.width + 4) * fraction
        healthBar.path = CGPath(rect: CGRect(x: -barWidth / 2, y: -2, width: barWidth, height: 4), transform: nil)

        if fraction > 0.5 {
            healthBar.fillColor = .red
        } else if fraction > 0.25 {
            healthBar.fillColor = .orange
        } else {
            healthBar.fillColor = SKColor(red: 1, green: 0.2, blue: 0.2, alpha: 1)
        }
    }

    func die() {
        guard !isDead else { return }
        isDead = true

        GameState.shared.addGold(stats.goldReward)
        GameState.shared.addXP(stats.xpReward)

        // Spawn gold pickup
        if let scene = self.scene {
            let goldNode = SKShapeNode(circleOfRadius: 5)
            goldNode.fillColor = .yellow
            goldNode.strokeColor = SKColor(red: 0.8, green: 0.6, blue: 0, alpha: 1)
            goldNode.position = self.position
            goldNode.name = "goldPickup"
            scene.addChild(goldNode)

            // Auto-collect after a moment
            let collect = SKAction.sequence([
                SKAction.wait(forDuration: 0.5),
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.removeFromParent()
            ])
            goldNode.run(collect)
        }

        // Death animation
        let deathAction = SKAction.sequence([
            SKAction.group([
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.scale(to: 0.5, duration: 0.3)
            ]),
            SKAction.removeFromParent()
        ])
        self.run(deathAction)
    }

    func update(deltaTime: TimeInterval) {
        guard !isDead else { return }
        attackCooldown = max(0, attackCooldown - deltaTime)

        // Apply knockback
        if knockbackVelocity > 0 {
            position.x += knockbackVelocity * CGFloat(deltaTime)
            knockbackVelocity *= 0.9
            if abs(knockbackVelocity) < 1 {
                knockbackVelocity = 0
            }
        }
    }
}

// MARK: - Physics Categories

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let player: UInt32 = 0x1 << 0
    static let enemy: UInt32 = 0x1 << 1
    static let playerAttack: UInt32 = 0x1 << 2
    static let soldierAttack: UInt32 = 0x1 << 3
    static let barricade: UInt32 = 0x1 << 4
    static let soldier: UInt32 = 0x1 << 5
    static let projectile: UInt32 = 0x1 << 6
    static let enemyAttack: UInt32 = 0x1 << 7
}
