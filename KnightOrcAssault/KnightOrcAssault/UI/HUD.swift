import SpriteKit

class HUD: SKNode {
    let waveLabel: SKLabelNode
    let goldLabel: SKLabelNode
    let levelLabel: SKLabelNode
    let xpBar: SKShapeNode
    let xpBarBG: SKShapeNode
    let barricadeBar: SKShapeNode
    let barricadeBarBG: SKShapeNode
    let barricadeLabel: SKLabelNode
    let enemyCountLabel: SKLabelNode
    let buffLabel: SKLabelNode

    var sceneSize: CGSize = .zero

    override init() {
        waveLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        goldLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        levelLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        enemyCountLabel = SKLabelNode(fontNamed: "Helvetica")
        buffLabel = SKLabelNode(fontNamed: "Helvetica")

        xpBarBG = SKShapeNode(rectOf: CGSize(width: 100, height: 6), cornerRadius: 3)
        xpBar = SKShapeNode(rectOf: CGSize(width: 100, height: 6), cornerRadius: 3)

        barricadeBarBG = SKShapeNode(rectOf: CGSize(width: 100, height: 8), cornerRadius: 4)
        barricadeBar = SKShapeNode(rectOf: CGSize(width: 100, height: 8), cornerRadius: 4)
        barricadeLabel = SKLabelNode(fontNamed: "Helvetica-Bold")

        super.init()

        self.zPosition = 900

        setupLabels()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func setupLabels() {
        // Wave label - top center
        waveLabel.fontSize = 18
        waveLabel.fontColor = .white
        waveLabel.horizontalAlignmentMode = .center
        waveLabel.verticalAlignmentMode = .top
        addChild(waveLabel)

        // Enemy count - below wave
        enemyCountLabel.fontSize = 13
        enemyCountLabel.fontColor = SKColor(red: 1, green: 0.8, blue: 0.8, alpha: 1)
        enemyCountLabel.horizontalAlignmentMode = .center
        enemyCountLabel.verticalAlignmentMode = .top
        addChild(enemyCountLabel)

        // Gold - top left
        goldLabel.fontSize = 16
        goldLabel.fontColor = SKColor(red: 1, green: 0.85, blue: 0, alpha: 1)
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.verticalAlignmentMode = .top
        addChild(goldLabel)

        // Level + XP - top right
        levelLabel.fontSize = 14
        levelLabel.fontColor = SKColor(red: 0.6, green: 0.8, blue: 1, alpha: 1)
        levelLabel.horizontalAlignmentMode = .right
        levelLabel.verticalAlignmentMode = .top
        addChild(levelLabel)

        xpBarBG.fillColor = SKColor(white: 0.2, alpha: 0.8)
        xpBarBG.strokeColor = SKColor(white: 0.4, alpha: 0.8)
        xpBarBG.lineWidth = 0.5
        addChild(xpBarBG)

        xpBar.fillColor = SKColor(red: 0.3, green: 0.6, blue: 1, alpha: 0.9)
        xpBar.strokeColor = .clear
        addChild(xpBar)

        // Barricade HP bar - left side
        barricadeBarBG.fillColor = SKColor(white: 0.2, alpha: 0.8)
        barricadeBarBG.strokeColor = SKColor(white: 0.4, alpha: 0.8)
        barricadeBarBG.lineWidth = 0.5
        addChild(barricadeBarBG)

        barricadeBar.fillColor = SKColor(red: 0.5, green: 0.3, blue: 0.15, alpha: 0.9)
        barricadeBar.strokeColor = .clear
        addChild(barricadeBar)

        barricadeLabel.fontSize = 10
        barricadeLabel.fontColor = .white
        barricadeLabel.horizontalAlignmentMode = .left
        barricadeLabel.verticalAlignmentMode = .center
        addChild(barricadeLabel)

        // Buff indicator
        buffLabel.fontSize = 12
        buffLabel.fontColor = .yellow
        buffLabel.horizontalAlignmentMode = .center
        buffLabel.verticalAlignmentMode = .top
        addChild(buffLabel)
    }

    func layout(for size: CGSize) {
        self.sceneSize = size
        let halfW = size.width / 2
        let halfH = size.height / 2
        let topMargin: CGFloat = 50 // Account for notch/status bar

        waveLabel.position = CGPoint(x: 0, y: halfH - topMargin)
        enemyCountLabel.position = CGPoint(x: 0, y: halfH - topMargin - 22)

        goldLabel.position = CGPoint(x: -halfW + 15, y: halfH - topMargin)

        levelLabel.position = CGPoint(x: halfW - 15, y: halfH - topMargin)
        xpBarBG.position = CGPoint(x: halfW - 65, y: halfH - topMargin - 18)
        xpBar.position = CGPoint(x: halfW - 65, y: halfH - topMargin - 18)

        barricadeBarBG.position = CGPoint(x: -halfW + 65, y: halfH - topMargin - 22)
        barricadeBar.position = CGPoint(x: -halfW + 65, y: halfH - topMargin - 22)
        barricadeLabel.position = CGPoint(x: -halfW + 15, y: halfH - topMargin - 22)

        buffLabel.position = CGPoint(x: 0, y: halfH - topMargin - 42)
    }

    func update() {
        let state = GameState.shared

        waveLabel.text = "Wave \(state.currentWave) / 50"
        goldLabel.text = "Gold: \(state.gold)"
        levelLabel.text = "Lv \(state.playerLevel)"

        // Update XP bar
        let xpFraction = CGFloat(state.playerXP) / CGFloat(state.xpToNextLevel)
        let xpWidth = 100 * xpFraction
        xpBar.path = CGPath(roundedRect: CGRect(x: -50, y: -3, width: xpWidth, height: 6),
                            cornerWidth: 3, cornerHeight: 3, transform: nil)

        // Update barricade bar
        let barricadeFraction = state.barricadeHP / state.barricadeMaxHP
        let barricadeWidth = 100 * barricadeFraction
        barricadeBar.path = CGPath(roundedRect: CGRect(x: -50, y: -4, width: barricadeWidth, height: 8),
                                   cornerWidth: 4, cornerHeight: 4, transform: nil)
        barricadeLabel.text = "Wall"

        if barricadeFraction > 0.5 {
            barricadeBar.fillColor = SKColor(red: 0.5, green: 0.3, blue: 0.15, alpha: 0.9)
        } else if barricadeFraction > 0.25 {
            barricadeBar.fillColor = .orange
        } else {
            barricadeBar.fillColor = .red
        }

        // Buff display
        var buffTexts: [String] = []
        for buff in state.activeBuffs {
            let name: String
            switch buff.stat {
            case .damage: name = "FURY"
            case .armor: name = "STONE"
            case .speed: name = "SWIFT"
            }
            buffTexts.append("\(name) \(Int(buff.remainingTime))s")
        }
        buffLabel.text = buffTexts.joined(separator: "  ")
    }

    func updateEnemyCount(_ remaining: Int, total: Int) {
        enemyCountLabel.text = "Enemies: \(remaining) / \(total)"
    }

    func showWaveAnnouncement(_ wave: Int) {
        let announcement = SKLabelNode(fontNamed: "Helvetica-Bold")
        announcement.fontSize = 32
        announcement.fontColor = .white

        if wave == 50 {
            announcement.text = "FINAL WAVE - ORC TITAN!"
            announcement.fontColor = .red
        } else {
            announcement.text = "Wave \(wave)"
        }

        announcement.position = CGPoint(x: 0, y: 0)
        announcement.alpha = 0
        announcement.zPosition = 950
        addChild(announcement)

        let appear = SKAction.fadeIn(withDuration: 0.3)
        let wait = SKAction.wait(forDuration: 1.5)
        let disappear = SKAction.fadeOut(withDuration: 0.5)
        let remove = SKAction.removeFromParent()
        announcement.run(SKAction.sequence([appear, wait, disappear, remove]))
    }

    func showSkillPointNotification() {
        let notification = SKLabelNode(fontNamed: "Helvetica-Bold")
        notification.text = "SKILL POINT AVAILABLE!"
        notification.fontSize = 16
        notification.fontColor = SKColor(red: 0.4, green: 0.9, blue: 1, alpha: 1)
        notification.position = CGPoint(x: 0, y: -30)
        notification.alpha = 0
        notification.zPosition = 950
        addChild(notification)

        let appear = SKAction.fadeIn(withDuration: 0.3)
        let wait = SKAction.wait(forDuration: 2.0)
        let disappear = SKAction.fadeOut(withDuration: 0.5)
        let remove = SKAction.removeFromParent()
        notification.run(SKAction.sequence([appear, wait, disappear, remove]))
    }
}
