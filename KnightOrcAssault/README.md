# Knight Orc Assault - iOS

A SpriteKit clone of the classic Flash tower-defense/action game Knight Orc Assault (originally by Ninja Kiwi, 2010) for iPhone and iPad.

## Gameplay

Defend your fortification against **50 waves** of increasingly dangerous orcs, goblins, ogres, and more. Earn gold and XP from defeating enemies, then upgrade your equipment, recruit soldiers, and unlock powerful skills between waves.

### Controls (Touch)

- **Left joystick**: Move your knight
- **ATK button**: Attack (melee or ranged depending on weapon)
- **FIX button** (hold): Repair barricade when standing near it
- **POT button**: Use a potion (auto-selects based on situation)
- **WPN button**: Cycle through owned weapons

### Features

- **50 hand-crafted waves** with escalating difficulty
- **8 enemy types**: Orc Grunt, Goblin Bomber, Orc Raider, Orc Soldier, Ogre, Orc Wizard, Ogre Soldier, and the Orc Titan boss
- **7 weapons**: Shortsword, Longsword, Battle Axe, War Flail, War Maul, Crossbow, Orcbane
- **5 armor tiers**: None through Adamantine Plate
- **2 shield types** with block mechanics
- **3 potion types**: Healing, Fury (damage buff), Stoneskin (armor buff)
- **5 soldier types**: Footman, Archer, Knight, Wizard, Shredder
- **16 skills** across 4 categories (Weapon Expertise, Defense, Combat, Training)
- **4-tier building upgrades** (Barracks and Blacksmith) to unlock advanced equipment and units
- **Full shop system** between waves for purchasing and equipping gear

## Building

1. Open `KnightOrcAssault.xcodeproj` in Xcode 14+
2. Select an iOS Simulator or device (iOS 15.0+)
3. Build and run (Cmd+R)

The game uses only SpriteKit shape nodes (no external art assets required), so it runs out of the box.

## Architecture

```
KnightOrcAssault/
├── AppDelegate.swift           # App entry point
├── GameViewController.swift    # SpriteKit view controller
├── Scenes/
│   ├── GameScene.swift         # Main gameplay (combat, waves, physics)
│   ├── MainMenuScene.swift     # Title screen
│   └── ShopScene.swift         # Between-wave shop/skills/upgrades
├── Models/
│   ├── Equipment.swift         # Weapons, armor, shields, potions
│   ├── GameState.swift         # Singleton game state, skills, calculations
│   ├── Enemy.swift             # Enemy types, stats, nodes, physics
│   ├── Player.swift            # Player knight node, combat, movement
│   ├── Soldier.swift           # Allied soldier types and AI
│   └── WaveManager.swift       # 50-wave spawning definitions
└── UI/
    ├── VirtualJoystick.swift   # Touch joystick control
    ├── HUD.swift               # Heads-up display overlay
    └── Barricade.swift         # Defensive wall node
```
