import SpriteKit

class ShopScene: SKScene {
    var onDismiss: (() -> Void)?
    var selectedTab: Int = 0 // 0=weapons, 1=armor, 2=potions, 3=soldiers, 4=buildings, 5=skills

    let tabNames = ["Weapons", "Armor", "Potions", "Soldiers", "Buildings", "Skills"]
    var tabButtons: [SKNode] = []
    var contentNode: SKNode!
    var goldLabel: SKLabelNode!
    var infoLabel: SKLabelNode!

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.1, green: 0.08, blue: 0.06, alpha: 1)
        setupUI()
        refreshContent()
    }

    func setupUI() {
        let halfW = size.width / 2
        let halfH = size.height / 2

        // Title
        let title = SKLabelNode(fontNamed: "Helvetica-Bold")
        title.text = "SHOP - Wave \(GameState.shared.currentWave)"
        title.fontSize = 22
        title.fontColor = SKColor(red: 1, green: 0.85, blue: 0, alpha: 1)
        title.position = CGPoint(x: 0, y: halfH - 55)
        title.zPosition = 10
        addChild(title)

        // Gold display
        goldLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        goldLabel.fontSize = 18
        goldLabel.fontColor = SKColor(red: 1, green: 0.85, blue: 0, alpha: 1)
        goldLabel.position = CGPoint(x: 0, y: halfH - 80)
        goldLabel.zPosition = 10
        addChild(goldLabel)
        updateGoldLabel()

        // Tab buttons across the top
        let tabWidth: CGFloat = size.width / CGFloat(tabNames.count)
        for (i, name) in tabNames.enumerated() {
            let tabBG = SKShapeNode(rectOf: CGSize(width: tabWidth - 4, height: 30), cornerRadius: 5)
            tabBG.fillColor = i == 0 ? SKColor(red: 0.3, green: 0.2, blue: 0.1, alpha: 1) : SKColor(red: 0.15, green: 0.1, blue: 0.08, alpha: 1)
            tabBG.strokeColor = SKColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 0.8)
            tabBG.lineWidth = 1
            tabBG.position = CGPoint(x: -halfW + tabWidth * CGFloat(i) + tabWidth / 2, y: halfH - 110)
            tabBG.zPosition = 10
            tabBG.name = "tab_\(i)"

            let tabLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
            tabLabel.text = name
            tabLabel.fontSize = 11
            tabLabel.fontColor = .white
            tabLabel.verticalAlignmentMode = .center
            tabLabel.name = "tab_\(i)"
            tabBG.addChild(tabLabel)

            addChild(tabBG)
            tabButtons.append(tabBG)
        }

        // Content area
        contentNode = SKNode()
        contentNode.zPosition = 10
        addChild(contentNode)

        // Info label at bottom
        infoLabel = SKLabelNode(fontNamed: "Helvetica")
        infoLabel.fontSize = 12
        infoLabel.fontColor = SKColor(white: 0.6, alpha: 1)
        infoLabel.position = CGPoint(x: 0, y: -halfH + 75)
        infoLabel.zPosition = 10
        infoLabel.numberOfLines = 2
        addChild(infoLabel)

        // Continue button
        let continueBtn = SKShapeNode(rectOf: CGSize(width: 180, height: 44), cornerRadius: 10)
        continueBtn.fillColor = SKColor(red: 0.2, green: 0.5, blue: 0.2, alpha: 1)
        continueBtn.strokeColor = SKColor(red: 0.3, green: 0.7, blue: 0.3, alpha: 1)
        continueBtn.lineWidth = 2
        continueBtn.position = CGPoint(x: 0, y: -halfH + 40)
        continueBtn.zPosition = 10
        continueBtn.name = "continue"

        let continueLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        continueLabel.text = "START WAVE"
        continueLabel.fontSize = 18
        continueLabel.fontColor = .white
        continueLabel.verticalAlignmentMode = .center
        continueLabel.name = "continue"
        continueBtn.addChild(continueLabel)

        addChild(continueBtn)

        // Repair button (free partial repair between waves)
        let state = GameState.shared
        if state.barricadeHP < state.barricadeMaxHP {
            // Free 25% repair between waves
            let repairAmount = state.barricadeMaxHP * 0.25
            state.barricadeHP = min(state.barricadeMaxHP, state.barricadeHP + repairAmount)
        }

        // Heal player partially between waves
        state.playerHP = min(state.playerMaxHP, state.playerHP + state.playerMaxHP * 0.3)
    }

    func updateGoldLabel() {
        goldLabel.text = "Gold: \(GameState.shared.gold)"
    }

    func refreshContent() {
        contentNode.removeAllChildren()

        // Update tab colors
        for (i, tab) in tabButtons.enumerated() {
            if let shape = tab as? SKShapeNode {
                shape.fillColor = i == selectedTab ?
                    SKColor(red: 0.3, green: 0.2, blue: 0.1, alpha: 1) :
                    SKColor(red: 0.15, green: 0.1, blue: 0.08, alpha: 1)
            }
        }

        switch selectedTab {
        case 0: showWeapons()
        case 1: showArmor()
        case 2: showPotions()
        case 3: showSoldiers()
        case 4: showBuildings()
        case 5: showSkills()
        default: break
        }
    }

    // MARK: - Shop Tabs

    func showWeapons() {
        let state = GameState.shared
        let startY: CGFloat = size.height / 2 - 145
        let rowHeight: CGFloat = 40

        for (i, weapon) in Weapon.all.enumerated() {
            let y = startY - CGFloat(i) * rowHeight
            let owned = state.ownedWeapons.contains(weapon.type)
            let equipped = state.equippedWeapon == weapon.type
            let canAfford = state.gold >= weapon.cost
            let levelOK = state.playerLevel >= weapon.levelRequired

            let row = createShopRow(
                name: weapon.type.rawValue,
                detail: "DMG: \(Int(weapon.damage)) | SPD: \(weapon.attackSpeed)s | RNG: \(Int(weapon.range))",
                cost: weapon.cost,
                owned: owned,
                equipped: equipped,
                canAfford: canAfford && levelOK,
                y: y,
                tag: "weapon_\(i)"
            )

            if !levelOK && !owned {
                let reqLabel = SKLabelNode(fontNamed: "Helvetica")
                reqLabel.text = "(Lv \(weapon.levelRequired))"
                reqLabel.fontSize = 10
                reqLabel.fontColor = .red
                reqLabel.position = CGPoint(x: size.width / 2 - 30, y: 0)
                reqLabel.verticalAlignmentMode = .center
                row.addChild(reqLabel)
            }

            contentNode.addChild(row)
        }
    }

    func showArmor() {
        let state = GameState.shared
        let startY: CGFloat = size.height / 2 - 145
        let rowHeight: CGFloat = 44

        // Armor
        for (i, armor) in Armor.all.enumerated() {
            let y = startY - CGFloat(i) * rowHeight
            let owned = state.ownedArmor.contains(armor.type)
            let equipped = state.equippedArmor == armor.type

            let detail = "DEF: \(Int(armor.damageReduction * 100))% | Slow: \(Int(armor.speedPenalty * 100))%"
            let row = createShopRow(
                name: armor.type.rawValue, detail: detail,
                cost: armor.cost, owned: owned, equipped: equipped,
                canAfford: state.gold >= armor.cost && state.playerLevel >= armor.levelRequired,
                y: y, tag: "armor_\(i)"
            )
            contentNode.addChild(row)
        }

        // Shields
        let shieldStartY = startY - CGFloat(Armor.all.count) * rowHeight - 20
        let shieldTitle = SKLabelNode(fontNamed: "Helvetica-Bold")
        shieldTitle.text = "-- Shields --"
        shieldTitle.fontSize = 14
        shieldTitle.fontColor = SKColor(white: 0.7, alpha: 1)
        shieldTitle.position = CGPoint(x: 0, y: shieldStartY)
        contentNode.addChild(shieldTitle)

        for (i, shield) in Shield.all.enumerated() {
            let y = shieldStartY - 25 - CGFloat(i) * rowHeight
            let owned = state.ownedShields.contains(shield.type)
            let equipped = state.equippedShield == shield.type

            let detail = "Block: \(Int(shield.blockChance * 100))% | Absorb: \(Int(shield.blockAmount))"
            let row = createShopRow(
                name: shield.type.rawValue, detail: detail,
                cost: shield.cost, owned: owned, equipped: equipped,
                canAfford: state.gold >= shield.cost && state.playerLevel >= shield.levelRequired,
                y: y, tag: "shield_\(i)"
            )
            contentNode.addChild(row)
        }
    }

    func showPotions() {
        let state = GameState.shared
        let startY: CGFloat = size.height / 2 - 145
        let rowHeight: CGFloat = 50

        for (i, potion) in Potion.all.enumerated() {
            let y = startY - CGFloat(i) * rowHeight
            let count = state.potionInventory[potion.type] ?? 0

            let row = SKNode()
            row.position = CGPoint(x: 0, y: y)
            row.name = "potion_\(i)"

            let bg = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 42), cornerRadius: 6)
            bg.fillColor = SKColor(red: 0.15, green: 0.12, blue: 0.1, alpha: 1)
            bg.strokeColor = SKColor(red: 0.3, green: 0.25, blue: 0.2, alpha: 0.5)
            bg.name = "potion_\(i)"
            row.addChild(bg)

            let nameLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
            nameLabel.text = "\(potion.type.rawValue) x\(count)"
            nameLabel.fontSize = 14
            nameLabel.fontColor = .white
            nameLabel.position = CGPoint(x: -size.width / 2 + 40, y: 5)
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.name = "potion_\(i)"
            row.addChild(nameLabel)

            let descLabel = SKLabelNode(fontNamed: "Helvetica")
            descLabel.text = potion.description
            descLabel.fontSize = 11
            descLabel.fontColor = SKColor(white: 0.6, alpha: 1)
            descLabel.position = CGPoint(x: -size.width / 2 + 40, y: -10)
            descLabel.horizontalAlignmentMode = .left
            row.addChild(descLabel)

            let buyLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
            buyLabel.text = "BUY \(potion.cost)g"
            buyLabel.fontSize = 13
            buyLabel.fontColor = state.gold >= potion.cost ? .yellow : .gray
            buyLabel.position = CGPoint(x: size.width / 2 - 60, y: -2)
            buyLabel.name = "potion_\(i)"
            row.addChild(buyLabel)

            contentNode.addChild(row)
        }
    }

    func showSoldiers() {
        let state = GameState.shared
        let startY: CGFloat = size.height / 2 - 145
        let rowHeight: CGFloat = 50

        let soldierLabel = SKLabelNode(fontNamed: "Helvetica")
        soldierLabel.text = "Soldiers: \(state.soldiers.count) / \(state.maxSoldiers)"
        soldierLabel.fontSize = 14
        soldierLabel.fontColor = SKColor(white: 0.7, alpha: 1)
        soldierLabel.position = CGPoint(x: 0, y: startY + 5)
        contentNode.addChild(soldierLabel)

        for (i, type) in SoldierType.allCases.enumerated() {
            let stats = SoldierStats.stats(for: type)
            let y = startY - 30 - CGFloat(i) * rowHeight
            let canRecruit = state.soldiers.count < state.maxSoldiers &&
                             state.gold >= stats.cost &&
                             state.barracksTier >= stats.requiredBarracksTier

            let row = SKNode()
            row.position = CGPoint(x: 0, y: y)
            row.name = "soldier_\(i)"

            let bg = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 42), cornerRadius: 6)
            bg.fillColor = SKColor(red: 0.15, green: 0.12, blue: 0.1, alpha: 1)
            bg.strokeColor = stats.requiredBarracksTier <= state.barracksTier ?
                SKColor(red: 0.3, green: 0.25, blue: 0.2, alpha: 0.5) :
                SKColor(red: 0.3, green: 0.1, blue: 0.1, alpha: 0.3)
            bg.name = "soldier_\(i)"
            row.addChild(bg)

            let nameLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
            nameLabel.text = type.rawValue
            nameLabel.fontSize = 14
            nameLabel.fontColor = stats.requiredBarracksTier <= state.barracksTier ? .white : .gray
            nameLabel.position = CGPoint(x: -size.width / 2 + 40, y: 5)
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.name = "soldier_\(i)"
            row.addChild(nameLabel)

            let detailLabel = SKLabelNode(fontNamed: "Helvetica")
            detailLabel.text = "HP:\(Int(stats.maxHP)) DMG:\(Int(stats.damage)) \(stats.isRanged ? "Ranged" : "Melee")"
            detailLabel.fontSize = 11
            detailLabel.fontColor = SKColor(white: 0.6, alpha: 1)
            detailLabel.position = CGPoint(x: -size.width / 2 + 40, y: -10)
            detailLabel.horizontalAlignmentMode = .left
            row.addChild(detailLabel)

            if stats.requiredBarracksTier > state.barracksTier {
                let reqLabel = SKLabelNode(fontNamed: "Helvetica")
                reqLabel.text = "Requires Tier \(stats.requiredBarracksTier) Barracks"
                reqLabel.fontSize = 10
                reqLabel.fontColor = .red
                reqLabel.position = CGPoint(x: size.width / 2 - 60, y: -2)
                row.addChild(reqLabel)
            } else {
                let costLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
                costLabel.text = canRecruit ? "HIRE \(stats.cost)g" : (state.soldiers.count >= state.maxSoldiers ? "FULL" : "\(stats.cost)g")
                costLabel.fontSize = 13
                costLabel.fontColor = canRecruit ? .yellow : .gray
                costLabel.position = CGPoint(x: size.width / 2 - 60, y: -2)
                costLabel.name = "soldier_\(i)"
                row.addChild(costLabel)
            }

            contentNode.addChild(row)
        }
    }

    func showBuildings() {
        let state = GameState.shared
        let startY: CGFloat = size.height / 2 - 145
        let rowHeight: CGFloat = 50

        let barracksUpgrades = buildingUpgrades.filter { $0.building == .barracks }
        let smithUpgrades = buildingUpgrades.filter { $0.building == .blacksmith }

        let barracksTitle = SKLabelNode(fontNamed: "Helvetica-Bold")
        barracksTitle.text = "-- Barracks (Tier \(state.barracksTier)) --"
        barracksTitle.fontSize = 14
        barracksTitle.fontColor = SKColor(white: 0.7, alpha: 1)
        barracksTitle.position = CGPoint(x: 0, y: startY)
        contentNode.addChild(barracksTitle)

        for (i, upgrade) in barracksUpgrades.enumerated() {
            let y = startY - 30 - CGFloat(i) * rowHeight
            let isCurrentTier = state.barracksTier == upgrade.tier
            let isNextTier = state.barracksTier == upgrade.tier - 1
            let canAfford = state.gold >= upgrade.cost

            let row = createBuildingRow(
                name: upgrade.name,
                detail: "Unlocks: \(upgrade.unlocks)",
                cost: upgrade.cost,
                isCurrent: isCurrentTier || state.barracksTier > upgrade.tier,
                isNext: isNextTier,
                canAfford: canAfford,
                y: y,
                tag: "barracks_\(i)"
            )
            contentNode.addChild(row)
        }

        let smithY = startY - 30 - CGFloat(barracksUpgrades.count) * rowHeight - 20
        let smithTitle = SKLabelNode(fontNamed: "Helvetica-Bold")
        smithTitle.text = "-- Blacksmith (Tier \(state.blacksmithTier)) --"
        smithTitle.fontSize = 14
        smithTitle.fontColor = SKColor(white: 0.7, alpha: 1)
        smithTitle.position = CGPoint(x: 0, y: smithY)
        contentNode.addChild(smithTitle)

        for (i, upgrade) in smithUpgrades.enumerated() {
            let y = smithY - 30 - CGFloat(i) * rowHeight
            let isCurrentTier = state.blacksmithTier == upgrade.tier
            let isNextTier = state.blacksmithTier == upgrade.tier - 1
            let canAfford = state.gold >= upgrade.cost

            let row = createBuildingRow(
                name: upgrade.name,
                detail: "Unlocks: \(upgrade.unlocks)",
                cost: upgrade.cost,
                isCurrent: isCurrentTier || state.blacksmithTier > upgrade.tier,
                isNext: isNextTier,
                canAfford: canAfford,
                y: y,
                tag: "smith_\(i)"
            )
            contentNode.addChild(row)
        }
    }

    func showSkills() {
        let state = GameState.shared
        let startY: CGFloat = size.height / 2 - 140
        let rowHeight: CGFloat = 36

        let spLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        spLabel.text = "Skill Points: \(state.skillPoints)"
        spLabel.fontSize = 16
        spLabel.fontColor = SKColor(red: 0.4, green: 0.8, blue: 1, alpha: 1)
        spLabel.position = CGPoint(x: 0, y: startY + 5)
        contentNode.addChild(spLabel)

        var currentCategory: SkillCategory?
        var yOffset: CGFloat = startY - 25

        for (i, skill) in allSkills.enumerated() {
            if skill.category != currentCategory {
                currentCategory = skill.category
                let catLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
                catLabel.text = "-- \(skill.category.rawValue) --"
                catLabel.fontSize = 12
                catLabel.fontColor = SKColor(white: 0.6, alpha: 1)
                catLabel.position = CGPoint(x: 0, y: yOffset)
                contentNode.addChild(catLabel)
                yOffset -= 20
            }

            let rank = state.skillRank(skill.id)
            let canUpgrade = state.canUpgradeSkill(skill)

            let row = SKNode()
            row.position = CGPoint(x: 0, y: yOffset)
            row.name = "skill_\(i)"

            let bg = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 28), cornerRadius: 4)
            bg.fillColor = canUpgrade ? SKColor(red: 0.12, green: 0.15, blue: 0.2, alpha: 1) : SKColor(red: 0.1, green: 0.08, blue: 0.06, alpha: 1)
            bg.strokeColor = canUpgrade ? SKColor(red: 0.3, green: 0.5, blue: 0.8, alpha: 0.5) : SKColor(white: 0.2, alpha: 0.3)
            bg.name = "skill_\(i)"
            row.addChild(bg)

            let nameLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
            nameLabel.text = "\(skill.name) [\(rank)/\(skill.maxRank)]"
            nameLabel.fontSize = 12
            nameLabel.fontColor = rank == skill.maxRank ? .yellow : .white
            nameLabel.position = CGPoint(x: -size.width / 2 + 40, y: -4)
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.name = "skill_\(i)"
            row.addChild(nameLabel)

            let descLabel = SKLabelNode(fontNamed: "Helvetica")
            descLabel.text = skill.description
            descLabel.fontSize = 9
            descLabel.fontColor = SKColor(white: 0.5, alpha: 1)
            descLabel.position = CGPoint(x: size.width / 2 - 40, y: -4)
            descLabel.horizontalAlignmentMode = .right
            row.addChild(descLabel)

            contentNode.addChild(row)
            yOffset -= rowHeight
        }
    }

    // MARK: - Helpers

    func createShopRow(name: String, detail: String, cost: Int, owned: Bool,
                       equipped: Bool, canAfford: Bool, y: CGFloat, tag: String) -> SKNode {
        let row = SKNode()
        row.position = CGPoint(x: 0, y: y)
        row.name = tag

        let bg = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 34), cornerRadius: 6)
        bg.fillColor = equipped ? SKColor(red: 0.2, green: 0.15, blue: 0.1, alpha: 1) : SKColor(red: 0.15, green: 0.12, blue: 0.1, alpha: 1)
        bg.strokeColor = equipped ? SKColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 0.8) : SKColor(red: 0.3, green: 0.25, blue: 0.2, alpha: 0.5)
        bg.name = tag
        row.addChild(bg)

        let nameLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        nameLabel.text = name
        nameLabel.fontSize = 13
        nameLabel.fontColor = equipped ? .yellow : .white
        nameLabel.position = CGPoint(x: -size.width / 2 + 40, y: 3)
        nameLabel.horizontalAlignmentMode = .left
        nameLabel.name = tag
        row.addChild(nameLabel)

        let detailLabel = SKLabelNode(fontNamed: "Helvetica")
        detailLabel.text = detail
        detailLabel.fontSize = 10
        detailLabel.fontColor = SKColor(white: 0.5, alpha: 1)
        detailLabel.position = CGPoint(x: -size.width / 2 + 40, y: -10)
        detailLabel.horizontalAlignmentMode = .left
        row.addChild(detailLabel)

        let statusLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        if equipped {
            statusLabel.text = "EQUIPPED"
            statusLabel.fontColor = .yellow
        } else if owned {
            statusLabel.text = "EQUIP"
            statusLabel.fontColor = .green
        } else if canAfford {
            statusLabel.text = "BUY \(cost)g"
            statusLabel.fontColor = .yellow
        } else {
            statusLabel.text = "\(cost)g"
            statusLabel.fontColor = .gray
        }
        statusLabel.fontSize = 12
        statusLabel.position = CGPoint(x: size.width / 2 - 50, y: -2)
        statusLabel.name = tag
        row.addChild(statusLabel)

        return row
    }

    func createBuildingRow(name: String, detail: String, cost: Int, isCurrent: Bool,
                          isNext: Bool, canAfford: Bool, y: CGFloat, tag: String) -> SKNode {
        let row = SKNode()
        row.position = CGPoint(x: 0, y: y)
        row.name = tag

        let bg = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 42), cornerRadius: 6)
        bg.fillColor = isCurrent ? SKColor(red: 0.2, green: 0.15, blue: 0.1, alpha: 1) : SKColor(red: 0.12, green: 0.1, blue: 0.08, alpha: 1)
        bg.strokeColor = isCurrent ? SKColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 0.8) : SKColor(white: 0.2, alpha: 0.3)
        bg.name = tag
        row.addChild(bg)

        let nameLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        nameLabel.text = name
        nameLabel.fontSize = 14
        nameLabel.fontColor = isCurrent ? .yellow : .white
        nameLabel.position = CGPoint(x: -size.width / 2 + 40, y: 5)
        nameLabel.horizontalAlignmentMode = .left
        row.addChild(nameLabel)

        let detailLabel = SKLabelNode(fontNamed: "Helvetica")
        detailLabel.text = detail
        detailLabel.fontSize = 11
        detailLabel.fontColor = SKColor(white: 0.5, alpha: 1)
        detailLabel.position = CGPoint(x: -size.width / 2 + 40, y: -10)
        detailLabel.horizontalAlignmentMode = .left
        row.addChild(detailLabel)

        let statusLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        if isCurrent {
            statusLabel.text = "BUILT"
            statusLabel.fontColor = .green
        } else if isNext && canAfford {
            statusLabel.text = "UPGRADE \(cost)g"
            statusLabel.fontColor = .yellow
        } else if isNext {
            statusLabel.text = "\(cost)g"
            statusLabel.fontColor = .gray
        } else {
            statusLabel.text = "LOCKED"
            statusLabel.fontColor = SKColor(white: 0.3, alpha: 1)
        }
        statusLabel.fontSize = 12
        statusLabel.position = CGPoint(x: size.width / 2 - 50, y: -2)
        statusLabel.name = tag
        row.addChild(statusLabel)

        return row
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        for node in nodes {
            guard let name = node.name else { continue }

            // Tab switching
            if name.hasPrefix("tab_") {
                if let idx = Int(name.replacingOccurrences(of: "tab_", with: "")) {
                    selectedTab = idx
                    refreshContent()
                    return
                }
            }

            // Continue button
            if name == "continue" {
                let gameScene = GameScene(size: self.size)
                gameScene.scaleMode = self.scaleMode
                view?.presentScene(gameScene, transition: SKTransition.push(with: .right, duration: 0.3))
                return
            }

            // Purchase handling
            handlePurchase(name: name)
        }
    }

    func handlePurchase(name: String) {
        let state = GameState.shared

        // Weapon purchase/equip
        if name.hasPrefix("weapon_") {
            if let idx = Int(name.replacingOccurrences(of: "weapon_", with: "")), idx < Weapon.all.count {
                let weapon = Weapon.all[idx]
                if state.ownedWeapons.contains(weapon.type) {
                    state.equippedWeapon = weapon.type
                } else if state.gold >= weapon.cost && state.playerLevel >= weapon.levelRequired {
                    state.gold -= weapon.cost
                    state.ownedWeapons.insert(weapon.type)
                    state.equippedWeapon = weapon.type
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        // Armor purchase/equip
        if name.hasPrefix("armor_") {
            if let idx = Int(name.replacingOccurrences(of: "armor_", with: "")), idx < Armor.all.count {
                let armor = Armor.all[idx]
                if state.ownedArmor.contains(armor.type) {
                    state.equippedArmor = armor.type
                } else if state.gold >= armor.cost && state.playerLevel >= armor.levelRequired {
                    state.gold -= armor.cost
                    state.ownedArmor.insert(armor.type)
                    state.equippedArmor = armor.type
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        // Shield purchase/equip
        if name.hasPrefix("shield_") {
            if let idx = Int(name.replacingOccurrences(of: "shield_", with: "")), idx < Shield.all.count {
                let shield = Shield.all[idx]
                if state.ownedShields.contains(shield.type) {
                    state.equippedShield = shield.type
                } else if state.gold >= shield.cost && state.playerLevel >= shield.levelRequired {
                    state.gold -= shield.cost
                    state.ownedShields.insert(shield.type)
                    state.equippedShield = shield.type
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        // Potion purchase
        if name.hasPrefix("potion_") {
            if let idx = Int(name.replacingOccurrences(of: "potion_", with: "")), idx < Potion.all.count {
                let potion = Potion.all[idx]
                if state.gold >= potion.cost {
                    state.gold -= potion.cost
                    state.potionInventory[potion.type] = (state.potionInventory[potion.type] ?? 0) + 1
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        // Soldier recruitment
        if name.hasPrefix("soldier_") {
            if let idx = Int(name.replacingOccurrences(of: "soldier_", with: "")), idx < SoldierType.allCases.count {
                let type = SoldierType.allCases[idx]
                let stats = SoldierStats.stats(for: type)
                if state.soldiers.count < state.maxSoldiers &&
                   state.gold >= stats.cost &&
                   state.barracksTier >= stats.requiredBarracksTier {
                    state.gold -= stats.cost
                    state.soldiers.append(SoldierData(type: type, hp: stats.maxHP, maxHP: stats.maxHP))
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        // Building upgrades
        if name.hasPrefix("barracks_") {
            if let idx = Int(name.replacingOccurrences(of: "barracks_", with: "")) {
                let upgrades = buildingUpgrades.filter { $0.building == .barracks }
                if idx < upgrades.count {
                    let upgrade = upgrades[idx]
                    if state.barracksTier == upgrade.tier - 1 && state.gold >= upgrade.cost {
                        state.gold -= upgrade.cost
                        state.barracksTier = upgrade.tier
                    }
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        if name.hasPrefix("smith_") {
            if let idx = Int(name.replacingOccurrences(of: "smith_", with: "")) {
                let upgrades = buildingUpgrades.filter { $0.building == .blacksmith }
                if idx < upgrades.count {
                    let upgrade = upgrades[idx]
                    if state.blacksmithTier == upgrade.tier - 1 && state.gold >= upgrade.cost {
                        state.gold -= upgrade.cost
                        state.blacksmithTier = upgrade.tier
                    }
                }
                updateGoldLabel()
                refreshContent()
            }
        }

        // Skill upgrades
        if name.hasPrefix("skill_") {
            if let idx = Int(name.replacingOccurrences(of: "skill_", with: "")), idx < allSkills.count {
                let skill = allSkills[idx]
                if state.upgradeSkill(skill) {
                    updateGoldLabel()
                    refreshContent()
                }
            }
        }
    }
}
