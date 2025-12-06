import Foundation

struct CombatResult {
    let attackRolls: [CombatDieResult]
    let defenseRolls: [CombatDieResult]
    let skulls: Int
    let shields: Int
    let damage: Int
    let defenderKilled: Bool
}

struct CombatService {
    /// Resolve combat between attacker and defender
    /// Returns combat result with dice rolls and damage
    func resolveCombat(
        attackerDice: Int,
        defenderDice: Int,
        attackerIsMonster: Bool,
        apply: (Int) -> Bool // closure to apply damage, returns true if killed
    ) -> CombatResult {
        // Roll attack dice
        let attackRolls = Dice.rollCombat(dice: attackerDice, forMonster: attackerIsMonster)
        let skulls = attackRolls.filter { $0.isHit }.count

        // Roll defense dice
        let defenseRolls = Dice.rollCombat(dice: defenderDice, forMonster: !attackerIsMonster)
        let shields = defenseRolls.filter { $0.isBlock }.count

        // Calculate damage
        let damage = max(0, skulls - shields)

        // Apply damage
        let killed = damage > 0 ? apply(damage) : false

        return CombatResult(
            attackRolls: attackRolls,
            defenseRolls: defenseRolls,
            skulls: skulls,
            shields: shields,
            damage: damage,
            defenderKilled: killed
        )
    }

    /// Hero attacks monster
    func heroAttacksMonster(hero: Character, monster: Monster) -> CombatResult {
        resolveCombat(
            attackerDice: hero.attackDice,
            defenderDice: monster.defenseDice,
            attackerIsMonster: false
        ) { damage in
            monster.takeDamage(damage)
            return !monster.isAlive
        }
    }

    /// Monster attacks hero
    func monsterAttacksHero(monster: Monster, hero: Character) -> CombatResult {
        resolveCombat(
            attackerDice: monster.attackDice,
            defenderDice: hero.defenseDice,
            attackerIsMonster: true
        ) { damage in
            hero.takeDamage(damage)
            return !hero.isAlive
        }
    }
}
