import Foundation

// MARK: - Weapon Types

enum WeaponType: String, CaseIterable {
    case shortsword = "Shortsword"
    case longsword = "Longsword"
    case battleAxe = "Battle Axe"
    case warFlail = "War Flail"
    case warMaul = "War Maul"
    case crossbow = "Crossbow"
    case orcbane = "Orcbane"
}

struct Weapon {
    let type: WeaponType
    let damage: CGFloat
    let attackSpeed: TimeInterval // seconds between attacks
    let range: CGFloat
    let cost: Int
    let isRanged: Bool
    let knockback: CGFloat
    let levelRequired: Int

    static let all: [Weapon] = [
        Weapon(type: .shortsword, damage: 8, attackSpeed: 0.5, range: 50, cost: 0,
               isRanged: false, knockback: 5, levelRequired: 1),
        Weapon(type: .longsword, damage: 14, attackSpeed: 0.6, range: 60, cost: 150,
               isRanged: false, knockback: 8, levelRequired: 3),
        Weapon(type: .battleAxe, damage: 22, attackSpeed: 0.8, range: 55, cost: 400,
               isRanged: false, knockback: 15, levelRequired: 6),
        Weapon(type: .warFlail, damage: 18, attackSpeed: 0.7, range: 65, cost: 600,
               isRanged: false, knockback: 20, levelRequired: 9),
        Weapon(type: .warMaul, damage: 30, attackSpeed: 1.0, range: 50, cost: 1000,
               isRanged: false, knockback: 25, levelRequired: 12),
        Weapon(type: .crossbow, damage: 12, attackSpeed: 1.2, range: 250, cost: 500,
               isRanged: true, knockback: 3, levelRequired: 5),
        Weapon(type: .orcbane, damage: 40, attackSpeed: 0.6, range: 65, cost: 3000,
               isRanged: false, knockback: 30, levelRequired: 18),
    ]

    static func weapon(for type: WeaponType) -> Weapon {
        return all.first { $0.type == type }!
    }
}

// MARK: - Armor Types

enum ArmorType: String, CaseIterable {
    case none = "No Armor"
    case leather = "Leather Armor"
    case chainMail = "Chain Mail"
    case fullPlate = "Full Plate"
    case adamantine = "Adamantine Plate"
}

struct Armor {
    let type: ArmorType
    let damageReduction: CGFloat // percentage 0-1
    let speedPenalty: CGFloat // percentage reduction to movement speed
    let cost: Int
    let levelRequired: Int

    static let all: [Armor] = [
        Armor(type: .none, damageReduction: 0, speedPenalty: 0, cost: 0, levelRequired: 1),
        Armor(type: .leather, damageReduction: 0.10, speedPenalty: 0, cost: 100, levelRequired: 1),
        Armor(type: .chainMail, damageReduction: 0.25, speedPenalty: 0.05, cost: 350, levelRequired: 4),
        Armor(type: .fullPlate, damageReduction: 0.40, speedPenalty: 0.12, cost: 800, levelRequired: 8),
        Armor(type: .adamantine, damageReduction: 0.55, speedPenalty: 0.18, cost: 2000, levelRequired: 14),
    ]

    static func armor(for type: ArmorType) -> Armor {
        return all.first { $0.type == type }!
    }
}

// MARK: - Shield Types

enum ShieldType: String, CaseIterable {
    case none = "No Shield"
    case standard = "Standard Shield"
    case templar = "Templar Shield"
}

struct Shield {
    let type: ShieldType
    let blockChance: CGFloat // percentage 0-1
    let blockAmount: CGFloat // flat damage blocked
    let cost: Int
    let levelRequired: Int

    static let all: [Shield] = [
        Shield(type: .none, blockChance: 0, blockAmount: 0, cost: 0, levelRequired: 1),
        Shield(type: .standard, blockChance: 0.20, blockAmount: 5, cost: 200, levelRequired: 3),
        Shield(type: .templar, blockChance: 0.35, blockAmount: 12, cost: 700, levelRequired: 10),
    ]

    static func shield(for type: ShieldType) -> Shield {
        return all.first { $0.type == type }!
    }
}

// MARK: - Potion Types

enum PotionType: String, CaseIterable {
    case healing = "Healing Potion"
    case fury = "Fury Potion"
    case stoneskin = "Stoneskin Potion"
}

struct Potion {
    let type: PotionType
    let cost: Int
    let duration: TimeInterval // 0 for instant
    let description: String

    var effect: PotionEffect {
        switch type {
        case .healing:
            return .heal(amount: 50)
        case .fury:
            return .buff(stat: .damage, multiplier: 1.5, duration: duration)
        case .stoneskin:
            return .buff(stat: .armor, multiplier: 2.0, duration: duration)
        }
    }

    static let all: [Potion] = [
        Potion(type: .healing, cost: 50, duration: 0, description: "Restores 50 HP instantly"),
        Potion(type: .fury, cost: 100, duration: 15, description: "1.5x damage for 15 seconds"),
        Potion(type: .stoneskin, cost: 100, duration: 15, description: "2x armor for 15 seconds"),
    ]
}

enum PotionEffect {
    case heal(amount: CGFloat)
    case buff(stat: BuffStat, multiplier: CGFloat, duration: TimeInterval)
}

enum BuffStat {
    case damage
    case armor
    case speed
}

struct ActiveBuff {
    let stat: BuffStat
    let multiplier: CGFloat
    var remainingTime: TimeInterval
}
