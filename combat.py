"""
Hero Quest - Combat System
Combat mechanics, attacks, and defense
"""

from typing import Union, Tuple, List
from game_entities import Character, Monster, Dice, CombatResult


class CombatLog:
    """Records combat events"""
    def __init__(self):
        self.events: List[str] = []

    def add(self, message: str):
        """Add a combat event"""
        self.events.append(message)

    def clear(self):
        """Clear the log"""
        self.events = []

    def get_log(self) -> str:
        """Get formatted log"""
        return "\n".join(self.events)


def resolve_combat(attacker: Union[Character, Monster],
                   defender: Union[Character, Monster],
                   log: CombatLog) -> Tuple[int, bool]:
    """
    Resolve a combat between attacker and defender
    Returns: (damage_dealt, defender_killed)
    """
    # Roll attack dice
    attack_rolls = Dice.roll_combat(
        attacker.attack_dice,
        is_defense=False,
        is_monster=isinstance(attacker, Monster)
    )

    skulls = sum(1 for r in attack_rolls if r == CombatResult.SKULL)

    log.add(f"{attacker} attacks {defender}!")
    log.add(f"  Attack: {attacker.attack_dice} dice -> {skulls} skull(s)")

    if skulls == 0:
        log.add(f"  Attack missed!")
        return 0, False

    # Roll defense dice
    defense_rolls = Dice.roll_combat(
        defender.defense_dice,
        is_defense=True,
        is_monster=isinstance(defender, Monster)
    )

    shields = sum(1 for r in defense_rolls if r in [CombatResult.WHITE_SHIELD, CombatResult.BLACK_SHIELD])

    log.add(f"  Defense: {defender.defense_dice} dice -> {shields} shield(s)")

    # Calculate damage
    damage = max(0, skulls - shields)

    if damage > 0:
        defender.take_damage(damage)
        log.add(f"  {defender} takes {damage} damage! ({defender.body_points} HP remaining)")

        if not defender.is_alive:
            log.add(f"  {defender} has been slain!")
            return damage, True
    else:
        log.add(f"  All attacks blocked!")

    return damage, False


def can_attack(attacker_pos, defender_pos, is_ranged: bool = False) -> bool:
    """
    Check if attacker can attack defender
    - Melee: must be adjacent (not diagonal)
    - Ranged: must have line of sight and not be adjacent
    """
    if is_ranged:
        # Ranged attacks cannot be used if adjacent
        return not attacker_pos.is_adjacent_to(defender_pos)
    else:
        # Melee attacks must be adjacent
        return attacker_pos.is_adjacent_to(defender_pos)


class Combat:
    """Combat manager"""
    def __init__(self):
        self.log = CombatLog()

    def attack(self, attacker: Union[Character, Monster],
              defender: Union[Character, Monster],
              is_ranged: bool = False) -> bool:
        """
        Execute an attack
        Returns True if defender was killed
        """
        self.log.clear()

        if not can_attack(attacker.position, defender.position, is_ranged):
            self.log.add(f"{attacker} cannot attack {defender} - out of range!")
            return False

        damage, killed = resolve_combat(attacker, defender, self.log)
        return killed

    def get_last_combat_log(self) -> str:
        """Get the last combat log"""
        return self.log.get_log()
