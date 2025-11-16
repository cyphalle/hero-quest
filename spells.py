"""
Hero Quest - Spell System
Magic spells for Wizard and Elf
"""

from enum import Enum
from typing import Optional, Union, List
from game_entities import Character, Monster, Dice, CombatResult


class MagicType(Enum):
    """Types of magic"""
    EARTH = "Terre"
    WATER = "Eau"
    AIR = "Air"
    FIRE = "Feu"


class Spell:
    """Base spell class"""
    def __init__(self, name: str, magic_type: MagicType, description: str, mind_cost: int = 0):
        self.name = name
        self.magic_type = magic_type
        self.description = description
        self.mind_cost = mind_cost
        self.used = False

    def can_cast(self, caster: Character) -> bool:
        """Check if spell can be cast"""
        if self.used:
            return False
        if caster.mind_points < self.mind_cost:
            return False
        return True

    def cast(self, caster: Character, target: Optional[Union[Character, Monster]] = None, **kwargs) -> str:
        """Cast the spell - returns result message"""
        if not self.can_cast(caster):
            return f"Cannot cast {self.name}!"

        self.used = True
        if self.mind_cost > 0:
            caster.mind_points -= self.mind_cost

        return self._execute(caster, target, **kwargs)

    def _execute(self, caster: Character, target: Optional[Union[Character, Monster]], **kwargs) -> str:
        """Execute spell effect - override in subclasses"""
        return f"{caster} casts {self.name}!"

    def reset(self):
        """Reset spell for new quest"""
        self.used = False


class HealingSpell(Spell):
    """Heal body points"""
    def __init__(self, name: str, magic_type: MagicType, heal_amount: int):
        super().__init__(name, magic_type, f"Heals {heal_amount} body points", mind_cost=0)
        self.heal_amount = heal_amount

    def _execute(self, caster: Character, target: Optional[Union[Character, Monster]], **kwargs) -> str:
        if target is None:
            target = caster

        if isinstance(target, Character):
            old_hp = target.body_points
            target.heal(self.heal_amount)
            healed = target.body_points - old_hp
            return f"{self.name}: {target} healed {healed} HP (now {target.body_points}/{target.max_body_points})"
        else:
            return f"{self.name} cannot heal monsters!"


class DamageSpell(Spell):
    """Deal damage to target"""
    def __init__(self, name: str, magic_type: MagicType, damage_dice: int):
        super().__init__(name, magic_type, f"Deals {damage_dice} combat dice of damage", mind_cost=0)
        self.damage_dice = damage_dice

    def _execute(self, caster: Character, target: Optional[Union[Character, Monster]], **kwargs) -> str:
        if target is None:
            return f"{self.name} requires a target!"

        # Roll damage dice
        rolls = Dice.roll_combat(self.damage_dice, is_defense=False, is_monster=False)
        skulls = sum(1 for r in rolls if r == CombatResult.SKULL)

        if skulls == 0:
            return f"{self.name}: Spell fizzles! No damage dealt."

        # Target defends
        defense_rolls = Dice.roll_combat(target.defense_dice, is_defense=True, is_monster=isinstance(target, Monster))
        shields = sum(1 for r in defense_rolls if r in [CombatResult.WHITE_SHIELD, CombatResult.BLACK_SHIELD])

        damage = max(0, skulls - shields)

        if damage > 0:
            target.take_damage(damage)
            msg = f"{self.name}: {target} takes {damage} damage!"
            if not target.is_alive:
                msg += f" {target} is slain!"
            else:
                msg += f" ({target.body_points} HP remaining)"
            return msg
        else:
            return f"{self.name}: All damage blocked by {target}!"


class DefenseSpell(Spell):
    """Increase defense temporarily"""
    def __init__(self, name: str, magic_type: MagicType, bonus_dice: int):
        super().__init__(name, magic_type, f"Adds {bonus_dice} defense dice", mind_cost=0)
        self.bonus_dice = bonus_dice

    def _execute(self, caster: Character, target: Optional[Union[Character, Monster]], **kwargs) -> str:
        if target is None:
            target = caster

        if isinstance(target, Character):
            # This would need a buff system to track temporary bonuses
            # For now, just return a message
            return f"{self.name}: {target} gains +{self.bonus_dice} defense dice! (Not yet implemented)"
        else:
            return f"{self.name} cannot buff monsters!"


class UtilitySpell(Spell):
    """Utility spells with special effects"""
    def __init__(self, name: str, magic_type: MagicType, description: str, effect_type: str):
        super().__init__(name, magic_type, description, mind_cost=0)
        self.effect_type = effect_type

    def _execute(self, caster: Character, target: Optional[Union[Character, Monster]], **kwargs) -> str:
        if self.effect_type == "pass_through_rock":
            return f"{self.name}: {caster} can pass through rock walls this turn! (Not yet implemented)"
        elif self.effect_type == "teleport":
            return f"{self.name}: {caster} teleports! (Not yet implemented)"
        elif self.effect_type == "courage":
            return f"{self.name}: All heroes gain courage! (Not yet implemented)"
        else:
            return f"{self.name}: Cast successfully!"


# Define all spells
SPELLS = {
    # Earth Magic
    "Heal Body": HealingSpell("Heal Body", MagicType.EARTH, heal_amount=4),
    "Rock Skin": DefenseSpell("Rock Skin", MagicType.EARTH, bonus_dice=2),
    "Pass Through Rock": UtilitySpell("Pass Through Rock", MagicType.EARTH,
                                       "Pass through walls this turn", "pass_through_rock"),

    # Water Magic
    "Healing Water": HealingSpell("Healing Water", MagicType.WATER, heal_amount=6),
    "Water of Strength": UtilitySpell("Water of Strength", MagicType.WATER,
                                       "Gain extra attack dice", "strength"),
    "Courage": UtilitySpell("Courage", MagicType.WATER,
                           "Remove fear effects", "courage"),

    # Air Magic
    "Speed": UtilitySpell("Speed", MagicType.AIR,
                         "Double movement this turn", "speed"),
    "Genie": DamageSpell("Genie", MagicType.AIR, damage_dice=6),
    "Tempest": DamageSpell("Tempest", MagicType.AIR, damage_dice=3),

    # Fire Magic
    "Ball of Flame": DamageSpell("Ball of Flame", MagicType.FIRE, damage_dice=3),
    "Fire of Wrath": DamageSpell("Fire of Wrath", MagicType.FIRE, damage_dice=4),
    "Sleep": UtilitySpell("Sleep", MagicType.FIRE,
                         "Put target to sleep", "sleep"),
}


class SpellBook:
    """Manages spells for a character"""
    def __init__(self):
        self.spells: List[Spell] = []

    def add_spell_set(self, magic_type: MagicType):
        """Add all spells of a magic type"""
        for spell in SPELLS.values():
            if spell.magic_type == magic_type:
                self.spells.append(spell)

    def get_available_spells(self, caster: Character) -> List[Spell]:
        """Get list of spells that can be cast"""
        return [s for s in self.spells if s.can_cast(caster)]

    def get_spell(self, name: str) -> Optional[Spell]:
        """Get spell by name"""
        for spell in self.spells:
            if spell.name.lower() == name.lower():
                return spell
        return None

    def reset_all(self):
        """Reset all spells for a new quest"""
        for spell in self.spells:
            spell.reset()


def initialize_wizard_spells() -> SpellBook:
    """Initialize spell book for Wizard (3 sets)"""
    # Wizard gets to choose 3 sets
    # For simplicity, give them Earth, Air, Fire by default
    book = SpellBook()
    book.add_spell_set(MagicType.EARTH)
    book.add_spell_set(MagicType.AIR)
    book.add_spell_set(MagicType.FIRE)
    return book


def initialize_elf_spells() -> SpellBook:
    """Initialize spell book for Elf (1 set)"""
    # Elf gets to choose 1 set
    # For simplicity, give them Water by default
    book = SpellBook()
    book.add_spell_set(MagicType.WATER)
    return book
