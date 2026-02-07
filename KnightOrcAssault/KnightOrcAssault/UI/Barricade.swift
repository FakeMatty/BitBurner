import SpriteKit

class BarricadeNode: SKNode {
    let wallBody: SKShapeNode
    let healthBar: SKShapeNode
    let healthBarBG: SKShapeNode
    let wallWidth: CGFloat = 20
    var wallHeight: CGFloat

    init(height: CGFloat) {
        self.wallHeight = height

        // Main wall body - stone/wood appearance
        wallBody = SKShapeNode(rectOf: CGSize(width: wallWidth, height: height))
        wallBody.fillColor = SKColor(red: 0.45, green: 0.35, blue: 0.25, alpha: 1)
        wallBody.strokeColor = SKColor(red: 0.55, green: 0.45, blue: 0.35, alpha: 1)
        wallBody.lineWidth = 2

        // Add stone texture lines
        let stoneLines = SKShapeNode()
        let path = CGMutablePath()
        let numLines = Int(height / 20)
        for i in 0..<numLines {
            let y = -height / 2 + CGFloat(i) * 20
            path.move(to: CGPoint(x: -wallWidth / 2, y: y))
            path.addLine(to: CGPoint(x: wallWidth / 2, y: y))
            // Vertical mortar offset alternating
            if i % 2 == 0 {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: 0, y: y + 20))
            } else {
                path.move(to: CGPoint(x: -wallWidth / 4, y: y))
                path.addLine(to: CGPoint(x: -wallWidth / 4, y: y + 20))
                path.move(to: CGPoint(x: wallWidth / 4, y: y))
                path.addLine(to: CGPoint(x: wallWidth / 4, y: y + 20))
            }
        }
        stoneLines.path = path
        stoneLines.strokeColor = SKColor(red: 0.35, green: 0.25, blue: 0.15, alpha: 0.5)
        stoneLines.lineWidth = 0.5
        wallBody.addChild(stoneLines)

        // Health bar
        let barWidth: CGFloat = 30
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barWidth, height: 5))
        healthBarBG.fillColor = SKColor(red: 0.2, green: 0, blue: 0, alpha: 0.8)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: height / 2 + 8)

        healthBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: 5))
        healthBar.fillColor = SKColor(red: 0.5, green: 0.3, blue: 0.15, alpha: 1)
        healthBar.strokeColor = .clear
        healthBar.position = CGPoint(x: 0, y: height / 2 + 8)

        super.init()

        self.name = "barricade"
        addChild(wallBody)
        addChild(healthBarBG)
        addChild(healthBar)

        // Physics body
        let physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: wallWidth, height: height))
        physicsBody.categoryBitMask = PhysicsCategory.barricade
        physicsBody.contactTestBitMask = PhysicsCategory.enemy
        physicsBody.collisionBitMask = PhysicsCategory.none
        physicsBody.affectedByGravity = false
        physicsBody.isDynamic = false
        self.physicsBody = physicsBody
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func takeDamage(_ amount: CGFloat) {
        let state = GameState.shared
        state.barricadeHP = max(0, state.barricadeHP - amount)
        updateHealthBar()

        // Shake effect
        let shake = SKAction.sequence([
            SKAction.moveBy(x: 3, y: 0, duration: 0.05),
            SKAction.moveBy(x: -6, y: 0, duration: 0.05),
            SKAction.moveBy(x: 3, y: 0, duration: 0.05),
        ])
        wallBody.run(shake)

        // Color flash
        let flash = SKAction.sequence([
            SKAction.run { self.wallBody.fillColor = SKColor(red: 0.7, green: 0.3, blue: 0.2, alpha: 1) },
            SKAction.wait(forDuration: 0.1),
            SKAction.run { self.updateAppearance() }
        ])
        wallBody.run(flash)
    }

    func repair(amount: CGFloat) {
        let state = GameState.shared
        state.barricadeHP = min(state.barricadeMaxHP, state.barricadeHP + amount)
        updateHealthBar()

        // Green flash for repair
        let flash = SKAction.sequence([
            SKAction.run { self.wallBody.fillColor = .green },
            SKAction.wait(forDuration: 0.15),
            SKAction.run { self.updateAppearance() }
        ])
        wallBody.run(flash)
    }

    func updateHealthBar() {
        let state = GameState.shared
        let fraction = max(state.barricadeHP / state.barricadeMaxHP, 0)
        let barWidth: CGFloat = 30 * fraction
        healthBar.path = CGPath(rect: CGRect(x: -barWidth / 2, y: -2.5, width: barWidth, height: 5), transform: nil)

        if fraction > 0.5 {
            healthBar.fillColor = SKColor(red: 0.5, green: 0.3, blue: 0.15, alpha: 1)
        } else if fraction > 0.25 {
            healthBar.fillColor = .orange
        } else {
            healthBar.fillColor = .red
        }
    }

    func updateAppearance() {
        let state = GameState.shared
        let fraction = state.barricadeHP / state.barricadeMaxHP

        if fraction > 0.6 {
            wallBody.fillColor = SKColor(red: 0.45, green: 0.35, blue: 0.25, alpha: 1)
        } else if fraction > 0.3 {
            wallBody.fillColor = SKColor(red: 0.4, green: 0.3, blue: 0.2, alpha: 1)
        } else {
            wallBody.fillColor = SKColor(red: 0.35, green: 0.25, blue: 0.15, alpha: 1)
        }
    }

    var isDestroyed: Bool {
        return GameState.shared.barricadeHP <= 0
    }
}
