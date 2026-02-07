import SpriteKit

struct WaveDefinition {
    let waveNumber: Int
    let enemies: [(type: EnemyType, count: Int)]
    let spawnInterval: TimeInterval
    let difficultyMultiplier: CGFloat
}

class WaveManager {
    var currentWave: Int = 0
    var enemiesRemaining: Int = 0
    var enemiesSpawned: Int = 0
    var totalEnemiesInWave: Int = 0
    var spawnTimer: TimeInterval = 0
    var isSpawning: Bool = false
    var waveComplete: Bool = false
    var spawnQueue: [(type: EnemyType, delay: TimeInterval)] = []
    var spawnIndex: Int = 0

    var currentWaveDefinition: WaveDefinition {
        return waveDefinition(for: currentWave)
    }

    func startWave(_ wave: Int) {
        currentWave = wave
        let definition = waveDefinition(for: wave)
        totalEnemiesInWave = definition.enemies.reduce(0) { $0 + $1.count }
        enemiesRemaining = totalEnemiesInWave
        enemiesSpawned = 0
        spawnTimer = 0
        isSpawning = true
        waveComplete = false
        spawnIndex = 0

        // Build spawn queue
        spawnQueue = []
        for group in definition.enemies {
            for _ in 0..<group.count {
                spawnQueue.append((type: group.type, delay: definition.spawnInterval))
            }
        }
        // Shuffle to mix enemy types
        spawnQueue.shuffle()
    }

    func update(deltaTime: TimeInterval) -> EnemyType? {
        guard isSpawning, spawnIndex < spawnQueue.count else { return nil }

        spawnTimer -= deltaTime
        if spawnTimer <= 0 {
            let entry = spawnQueue[spawnIndex]
            spawnTimer = entry.delay
            spawnIndex += 1
            enemiesSpawned += 1

            if spawnIndex >= spawnQueue.count {
                isSpawning = false
            }

            return entry.type
        }
        return nil
    }

    func enemyKilled() {
        enemiesRemaining -= 1
        if enemiesRemaining <= 0 && !isSpawning {
            waveComplete = true
        }
    }

    func difficultyMultiplier(for wave: Int) -> CGFloat {
        // Gradual difficulty scaling
        return 1.0 + CGFloat(wave - 1) * 0.08
    }

    func waveDefinition(for wave: Int) -> WaveDefinition {
        let mult = difficultyMultiplier(for: wave)
        let interval: TimeInterval = max(0.4, 1.5 - Double(wave) * 0.02)

        switch wave {
        // Early waves (1-10): Grunts and Goblin Bombers
        case 1:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 5)],
                                  spawnInterval: 1.5, difficultyMultiplier: mult)
        case 2:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 8)],
                                  spawnInterval: 1.3, difficultyMultiplier: mult)
        case 3:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 6), (.goblinBomber, 2)],
                                  spawnInterval: 1.3, difficultyMultiplier: mult)
        case 4:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 8), (.goblinBomber, 3)],
                                  spawnInterval: 1.2, difficultyMultiplier: mult)
        case 5:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 10), (.goblinBomber, 4)],
                                  spawnInterval: 1.1, difficultyMultiplier: mult)
        case 6:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 8), (.orcRaider, 3), (.goblinBomber, 3)],
                                  spawnInterval: 1.1, difficultyMultiplier: mult)
        case 7:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 6), (.orcRaider, 5), (.goblinBomber, 4)],
                                  spawnInterval: 1.0, difficultyMultiplier: mult)
        case 8:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcRaider, 8), (.goblinBomber, 5)],
                                  spawnInterval: 1.0, difficultyMultiplier: mult)
        case 9:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcGrunt, 10), (.orcRaider, 5), (.goblinBomber, 4)],
                                  spawnInterval: 0.9, difficultyMultiplier: mult)
        case 10:
            return WaveDefinition(waveNumber: wave, enemies: [(.orcRaider, 8), (.orcSoldier, 3), (.goblinBomber, 5)],
                                  spawnInterval: 0.9, difficultyMultiplier: mult)

        // Mid waves (11-25): Orc Soldiers and Ogres join
        case 11...15:
            let grunts = 8 + (wave - 11)
            let raiders = 4 + (wave - 11)
            let soldiers = 2 + (wave - 11)
            let bombers = 3 + (wave - 11) / 2
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcGrunt, grunts), (.orcRaider, raiders),
                                            (.orcSoldier, soldiers), (.goblinBomber, bombers)],
                                  spawnInterval: interval, difficultyMultiplier: mult)
        case 16...20:
            let raiders = 5 + (wave - 16)
            let soldiers = 4 + (wave - 16)
            let ogres = 1 + (wave - 16) / 2
            let bombers = 4 + (wave - 16) / 2
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcRaider, raiders), (.orcSoldier, soldiers),
                                            (.ogre, ogres), (.goblinBomber, bombers)],
                                  spawnInterval: interval, difficultyMultiplier: mult)
        case 21...25:
            let soldiers = 6 + (wave - 21)
            let ogres = 2 + (wave - 21) / 2
            let bombers = 5
            let wizards = (wave - 21)
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcSoldier, soldiers), (.ogre, ogres),
                                            (.goblinBomber, bombers), (.orcWizard, wizards)],
                                  spawnInterval: interval, difficultyMultiplier: mult)

        // Late waves (26-40): Wizards and Ogre Soldiers
        case 26...30:
            let soldiers = 8 + (wave - 26)
            let ogres = 3 + (wave - 26) / 2
            let wizards = 2 + (wave - 26) / 2
            let ogreSoldiers = (wave - 26) / 2
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcSoldier, soldiers), (.ogre, ogres),
                                            (.orcWizard, wizards), (.ogreSoldier, ogreSoldiers)],
                                  spawnInterval: interval, difficultyMultiplier: mult)
        case 31...40:
            let soldiers = 6 + (wave - 31)
            let ogres = 3 + (wave - 31) / 3
            let wizards = 3 + (wave - 31) / 2
            let ogreSoldiers = 2 + (wave - 31) / 2
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcSoldier, soldiers), (.ogre, ogres),
                                            (.orcWizard, wizards), (.ogreSoldier, ogreSoldiers)],
                                  spawnInterval: interval, difficultyMultiplier: mult)

        // Endgame waves (41-49): Maximum intensity
        case 41...49:
            let soldiers = 10 + (wave - 41) * 2
            let ogres = 4 + (wave - 41)
            let wizards = 4 + (wave - 41)
            let ogreSoldiers = 3 + (wave - 41)
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcSoldier, soldiers), (.ogre, ogres),
                                            (.orcWizard, wizards), (.ogreSoldier, ogreSoldiers)],
                                  spawnInterval: interval, difficultyMultiplier: mult)

        // Wave 50: BOSS WAVE
        case 50:
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.orcTitan, 1), (.ogreSoldier, 6),
                                            (.orcWizard, 8), (.orcSoldier, 12)],
                                  spawnInterval: 0.8, difficultyMultiplier: mult)

        default:
            // Endless mode beyond 50 if desired
            let baseCount = 15 + (wave - 50) * 2
            return WaveDefinition(waveNumber: wave,
                                  enemies: [(.ogreSoldier, baseCount / 3),
                                            (.orcWizard, baseCount / 3),
                                            (.orcSoldier, baseCount / 3)],
                                  spawnInterval: 0.4, difficultyMultiplier: mult)
        }
    }
}
