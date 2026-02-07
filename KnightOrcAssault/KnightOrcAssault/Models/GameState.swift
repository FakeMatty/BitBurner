import Foundation
import SpriteKit

// MARK: - Skill Tree

enum SkillCategory: String, CaseIterable {
    case weaponExpertise = "Weapon Expertise"
    case defense = "Defense"
    case combatManeuvers = "Combat"
    case training = "Training"
}

struct Skill {
    let id: String
    let name: String
    let category: SkillCategory
    let maxRank: Int
    let description: String
    let levelRequired: Int
}

let allSkills: [Skill] = [
    // Weapon Expertise
    Skill(id: "sword_mastery", name: "Sword Mastery", category: .weaponExpertise,
          maxRank: 5, description: "+10% sword damage per rank", levelRequired: 1),
    Skill(id: "axe_mastery", name: "Axe Mastery", category: .weaponExpertise,
          maxRank: 5, description: "+10% axe damage per rank", levelRequired: 1),
    Skill(id: "ranged_mastery", name: "Ranged Mastery", category: .weaponExpertise,
          maxRank: 5, description: "+10% crossbow damage per rank", levelRequired: 3),
    Skill(id: "weapon_speed", name: "Weapon Speed", category: .weaponExpertise,
          maxRank: 3, description: "+8% attack speed per rank", levelRequired: 5),

    // Defense
    Skill(id: "vitality", name: "Vitality", category: .defense,
          maxRank: 5, description: "+20 max HP per rank", levelRequired: 1),
    Skill(id: "thick_skin", name: "Thick Skin", category: .defense,
          maxRank: 3, description: "+5% damage reduction per rank", levelRequired: 3),
    Skill(id: "shield_wall", name: "Shield Wall", category: .defense,
          maxRank: 3, description: "+10% block chance per rank", levelRequired: 6),
    Skill(id: "fortify", name: "Fortify", category: .defense,
          maxRank: 3, description: "+15% barricade HP per rank", levelRequired: 4),

    // Combat Maneuvers
    Skill(id: "critical_strike", name: "Critical Strike", category: .combatManeuvers,
          maxRank: 5, description: "+5% crit chance per rank (2x damage)", levelRequired: 2),
    Skill(id: "swift_feet", name: "Swift Feet", category: .combatManeuvers,
          maxRank: 3, description: "+10% movement speed per rank", levelRequired: 1),
    Skill(id: "cleave", name: "Cleave", category: .combatManeuvers,
          maxRank: 3, description: "+15% attack area per rank", levelRequired: 7),
    Skill(id: "gold_find", name: "Gold Find", category: .combatManeuvers,
          maxRank: 5, description: "+10% gold earned per rank", levelRequired: 3),

    // Training
    Skill(id: "soldier_hp", name: "Soldier Vitality", category: .training,
          maxRank: 5, description: "+15% soldier HP per rank", levelRequired: 2),
    Skill(id: "soldier_dmg", name: "Soldier Power", category: .training,
          maxRank: 5, description: "+10% soldier damage per rank", levelRequired: 4),
    Skill(id: "max_soldiers", name: "Leadership", category: .training,
          maxRank: 3, description: "+1 max soldier per rank", levelRequired: 6),
]

// MARK: - Building Tiers

enum BuildingType: String {
    case barracks = "Barracks"
    case blacksmith = "Blacksmith"
}

struct BuildingUpgrade {
    let building: BuildingType
    let tier: Int
    let name: String
    let cost: Int
    let unlocks: String
}

let buildingUpgrades: [BuildingUpgrade] = [
    BuildingUpgrade(building: .barracks, tier: 1, name: "Barracks", cost: 0, unlocks: "Footmen"),
    BuildingUpgrade(building: .barracks, tier: 2, name: "Training Grounds", cost: 500, unlocks: "Archers"),
    BuildingUpgrade(building: .barracks, tier: 3, name: "War Academy", cost: 1500, unlocks: "Knights"),
    BuildingUpgrade(building: .barracks, tier: 4, name: "Knight Academy", cost: 4000, unlocks: "Wizards, Shredders"),

    BuildingUpgrade(building: .blacksmith, tier: 1, name: "Blacksmith", cost: 0, unlocks: "Basic weapons"),
    BuildingUpgrade(building: .blacksmith, tier: 2, name: "Weaponsmith", cost: 500, unlocks: "Battle Axe, Crossbow"),
    BuildingUpgrade(building: .blacksmith, tier: 3, name: "War Forge", cost: 1500, unlocks: "War Flail, War Maul"),
    BuildingUpgrade(building: .blacksmith, tier: 4, name: "Armory", cost: 4000, unlocks: "Orcbane, Adamantine"),
]

// MARK: - Game State

class GameState {
    static let shared = GameState()

    // Player stats
    var playerLevel: Int = 1
    var playerXP: Int = 0
    var xpToNextLevel: Int = 100
    var skillPoints: Int = 0
    var skillRanks: [String: Int] = [:]

    // Resources
    var gold: Int = 50
    var totalGoldEarned: Int = 0

    // Equipment
    var equippedWeapon: WeaponType = .shortsword
    var equippedArmor: ArmorType = .none
    var equippedShield: ShieldType = .none
    var ownedWeapons: Set<WeaponType> = [.shortsword]
    var ownedArmor: Set<ArmorType> = [.none]
    var ownedShields: Set<ShieldType> = [.none]
    var potionInventory: [PotionType: Int] = [:]

    // Wave progress
    var currentWave: Int = 0
    var maxWaveReached: Int = 0

    // Buildings
    var barracksTier: Int = 1
    var blacksmithTier: Int = 1

    // Barricade
    var barricadeMaxHP: CGFloat = 200
    var barricadeHP: CGFloat = 200

    // Soldiers
    var soldiers: [SoldierData] = []
    var maxSoldiers: Int = 3

    // Player health
    var playerMaxHP: CGFloat = 100
    var playerHP: CGFloat = 100

    // Active buffs
    var activeBuffs: [ActiveBuff] = []

    // Computed properties
    var currentWeapon: Weapon { Weapon.weapon(for: equippedWeapon) }
    var currentArmor: Armor { Armor.armor(for: equippedArmor) }
    var currentShield: Shield { Shield.shield(for: equippedShield) }

    func reset() {
        playerLevel = 1
        playerXP = 0
        xpToNextLevel = 100
        skillPoints = 0
        skillRanks = [:]
        gold = 50
        totalGoldEarned = 0
        equippedWeapon = .shortsword
        equippedArmor = .none
        equippedShield = .none
        ownedWeapons = [.shortsword]
        ownedArmor = [.none]
        ownedShields = [.none]
        potionInventory = [:]
        currentWave = 0
        maxWaveReached = 0
        barracksTier = 1
        blacksmithTier = 1
        barricadeMaxHP = 200
        barricadeHP = 200
        soldiers = []
        maxSoldiers = 3
        playerMaxHP = 100
        playerHP = 100
        activeBuffs = []
    }

    // MARK: - XP & Leveling

    func addXP(_ amount: Int) {
        playerXP += amount
        while playerXP >= xpToNextLevel {
            playerXP -= xpToNextLevel
            playerLevel += 1
            skillPoints += 1
            xpToNextLevel = Int(Double(xpToNextLevel) * 1.15)
        }
    }

    func addGold(_ amount: Int) {
        let goldFindBonus = 1.0 + Double(skillRank("gold_find")) * 0.10
        let adjusted = Int(Double(amount) * goldFindBonus)
        gold += adjusted
        totalGoldEarned += adjusted
    }

    // MARK: - Skills

    func skillRank(_ id: String) -> Int {
        return skillRanks[id] ?? 0
    }

    func canUpgradeSkill(_ skill: Skill) -> Bool {
        guard skillPoints > 0 else { return false }
        guard playerLevel >= skill.levelRequired else { return false }
        return skillRank(skill.id) < skill.maxRank
    }

    func upgradeSkill(_ skill: Skill) -> Bool {
        guard canUpgradeSkill(skill) else { return false }
        skillRanks[skill.id] = skillRank(skill.id) + 1
        skillPoints -= 1
        applyPassiveSkills()
        return true
    }

    func applyPassiveSkills() {
        // Vitality
        let baseHP: CGFloat = 100
        let vitalityBonus = CGFloat(skillRank("vitality")) * 20
        playerMaxHP = baseHP + vitalityBonus

        // Fortify
        let baseBarricadeHP: CGFloat = 200
        let fortifyBonus = 1.0 + CGFloat(skillRank("fortify")) * 0.15
        barricadeMaxHP = baseBarricadeHP * fortifyBonus

        // Leadership
        maxSoldiers = 3 + skillRank("max_soldiers")
    }

    // MARK: - Damage Calculation

    func calculatePlayerDamage() -> CGFloat {
        var damage = currentWeapon.damage

        // Weapon mastery bonuses
        switch currentWeapon.type {
        case .shortsword, .longsword, .orcbane:
            damage *= 1.0 + CGFloat(skillRank("sword_mastery")) * 0.10
        case .battleAxe:
            damage *= 1.0 + CGFloat(skillRank("axe_mastery")) * 0.10
        case .crossbow:
            damage *= 1.0 + CGFloat(skillRank("ranged_mastery")) * 0.10
        default:
            break
        }

        // Fury buff
        for buff in activeBuffs where buff.stat == .damage {
            damage *= buff.multiplier
        }

        // Critical strike
        let critChance = CGFloat(skillRank("critical_strike")) * 0.05
        if CGFloat.random(in: 0...1) < critChance {
            damage *= 2.0
        }

        return damage
    }

    func calculateDamageReduction() -> CGFloat {
        var reduction = currentArmor.damageReduction
        reduction += CGFloat(skillRank("thick_skin")) * 0.05

        // Stoneskin buff
        for buff in activeBuffs where buff.stat == .armor {
            reduction *= buff.multiplier
        }

        return min(reduction, 0.80) // Cap at 80%
    }

    func calculateBlockChance() -> CGFloat {
        var chance = currentShield.blockChance
        chance += CGFloat(skillRank("shield_wall")) * 0.10
        return min(chance, 0.60) // Cap at 60%
    }

    func calculateMoveSpeed() -> CGFloat {
        let baseSpeed: CGFloat = 150
        let armorPenalty = 1.0 - currentArmor.speedPenalty
        let speedBonus = 1.0 + CGFloat(skillRank("swift_feet")) * 0.10
        return baseSpeed * armorPenalty * speedBonus
    }

    func calculateAttackSpeed() -> TimeInterval {
        let base = currentWeapon.attackSpeed
        let bonus = 1.0 + Double(skillRank("weapon_speed")) * 0.08
        return base / bonus
    }

    // MARK: - Potion Usage

    func usePotion(_ type: PotionType) -> Bool {
        guard let count = potionInventory[type], count > 0 else { return false }
        potionInventory[type] = count - 1

        let potion = Potion.all.first { $0.type == type }!
        switch potion.effect {
        case .heal(let amount):
            playerHP = min(playerHP + amount, playerMaxHP)
        case .buff(let stat, let multiplier, let duration):
            activeBuffs.append(ActiveBuff(stat: stat, multiplier: multiplier, remainingTime: duration))
        }
        return true
    }

    func updateBuffs(deltaTime: TimeInterval) {
        for i in (0..<activeBuffs.count).reversed() {
            activeBuffs[i].remainingTime -= deltaTime
            if activeBuffs[i].remainingTime <= 0 {
                activeBuffs.remove(at: i)
            }
        }
    }

    // MARK: - Soldier Damage Calculation

    func soldierDamageMultiplier() -> CGFloat {
        return 1.0 + CGFloat(skillRank("soldier_dmg")) * 0.10
    }

    func soldierHPMultiplier() -> CGFloat {
        return 1.0 + CGFloat(skillRank("soldier_hp")) * 0.15
    }
}
