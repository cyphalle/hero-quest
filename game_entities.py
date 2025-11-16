"""
Hero Quest - Game Entities
Core classes for characters, monsters, and game items
"""

import random
from enum import Enum
from typing import List, Optional, Tuple
from dataclasses import dataclass, field


class DiceType(Enum):
    """Types of dice in Hero Quest"""
    COMBAT = "combat"  # Special dice with skulls and shields
    MOVEMENT = "movement"  # Regular 6-sided dice


class CombatResult(Enum):
    """Results on combat dice"""
    SKULL = "skull"  # Attack hit
    WHITE_SHIELD = "white_shield"  # Hero defense
    BLACK_SHIELD = "black_shield"  # Monster defense
    BLANK = "blank"  # No result


class Dice:
    """Dice rolling system for Hero Quest"""

    @staticmethod
    def roll_movement(num_dice: int = 1) -> int:
        """Roll movement dice (1-6)"""
        return sum(random.randint(1, 6) for _ in range(num_dice))

    @staticmethod
    def roll_combat(num_dice: int = 1, is_defense: bool = False, is_monster: bool = False) -> List[CombatResult]:
        """
        Roll combat dice
        Combat dice have: 3 skulls, 2 shields, 1 blank per die
        """
        results = []
        for _ in range(num_dice):
            roll = random.randint(1, 6)
            if roll <= 3:
                results.append(CombatResult.SKULL)
            elif roll <= 5:
                if is_monster:
                    results.append(CombatResult.BLACK_SHIELD)
                else:
                    results.append(CombatResult.WHITE_SHIELD)
            else:
                results.append(CombatResult.BLANK)
        return results


@dataclass
class Position:
    """Position on the game board"""
    x: int
    y: int

    def __eq__(self, other):
        if not isinstance(other, Position):
            return False
        return self.x == other.x and self.y == other.y

    def __hash__(self):
        return hash((self.x, self.y))

    def distance_to(self, other: 'Position') -> int:
        """Manhattan distance"""
        return abs(self.x - other.x) + abs(self.y - other.y)

    def is_adjacent_to(self, other: 'Position') -> bool:
        """Check if positions are adjacent (not diagonal)"""
        dx = abs(self.x - other.x)
        dy = abs(self.y - other.y)
        return (dx == 1 and dy == 0) or (dx == 0 and dy == 1)

    def get_adjacent_positions(self) -> List['Position']:
        """Get all adjacent positions (not diagonal)"""
        return [
            Position(self.x + 1, self.y),
            Position(self.x - 1, self.y),
            Position(self.x, self.y + 1),
            Position(self.x, self.y - 1)
        ]


class CharacterClass(Enum):
    """Hero character classes"""
    BARBARIAN = "Barbare"
    DWARF = "Nain"
    ELF = "Elfe"
    WIZARD = "Enchanteur"


@dataclass
class Character:
    """Player character"""
    name: str
    char_class: CharacterClass
    body_points: int
    max_body_points: int
    mind_points: int
    max_mind_points: int
    attack_dice: int
    defense_dice: int
    movement_dice: int
    position: Optional[Position] = None
    gold: int = 0
    equipment: List[str] = field(default_factory=list)
    spells: List[str] = field(default_factory=list)
    is_alive: bool = True

    def take_damage(self, damage: int):
        """Take damage and check if character dies"""
        self.body_points = max(0, self.body_points - damage)
        if self.body_points == 0:
            self.is_alive = False

    def heal(self, amount: int):
        """Heal damage (cannot exceed max)"""
        self.body_points = min(self.max_body_points, self.body_points + amount)

    def can_move(self) -> bool:
        """Check if character can move"""
        return self.is_alive

    def __str__(self):
        return f"{self.name} ({self.char_class.value})"


@dataclass
class MonsterType:
    """Monster type definition"""
    name: str
    attack_dice: int
    defense_dice: int
    body_points: int
    movement_speed: int


class Monster:
    """Monster instance"""
    def __init__(self, monster_type: MonsterType, position: Optional[Position] = None):
        self.monster_type = monster_type
        self.position = position
        self.body_points = monster_type.body_points
        self.is_alive = True

    @property
    def name(self) -> str:
        return self.monster_type.name

    @property
    def attack_dice(self) -> int:
        return self.monster_type.attack_dice

    @property
    def defense_dice(self) -> int:
        return self.monster_type.defense_dice

    @property
    def movement_speed(self) -> int:
        return self.monster_type.movement_speed

    def take_damage(self, damage: int):
        """Take damage and check if monster dies"""
        self.body_points = max(0, self.body_points - damage)
        if self.body_points == 0:
            self.is_alive = False

    def __str__(self):
        return self.name


# Pre-defined character stats
CHARACTER_STATS = {
    CharacterClass.BARBARIAN: {
        "body_points": 8,
        "mind_points": 2,
        "attack_dice": 3,
        "defense_dice": 2,
        "movement_dice": 2
    },
    CharacterClass.DWARF: {
        "body_points": 7,
        "mind_points": 3,
        "attack_dice": 2,
        "defense_dice": 2,
        "movement_dice": 2
    },
    CharacterClass.ELF: {
        "body_points": 6,
        "mind_points": 4,
        "attack_dice": 2,
        "defense_dice": 2,
        "movement_dice": 2
    },
    CharacterClass.WIZARD: {
        "body_points": 4,
        "mind_points": 6,
        "attack_dice": 1,
        "defense_dice": 2,
        "movement_dice": 2
    }
}


# Pre-defined monster types
MONSTER_TYPES = {
    "Goblin": MonsterType("Goblin", attack_dice=2, defense_dice=1, body_points=1, movement_speed=10),
    "Orc": MonsterType("Orc", attack_dice=2, defense_dice=2, body_points=1, movement_speed=8),
    "Fimir": MonsterType("Fimir", attack_dice=3, defense_dice=2, body_points=1, movement_speed=6),
    "Chaos Warrior": MonsterType("Chaos Warrior", attack_dice=3, defense_dice=3, body_points=1, movement_speed=6),
    "Skeleton": MonsterType("Skeleton", attack_dice=1, defense_dice=1, body_points=1, movement_speed=8),
    "Zombie": MonsterType("Zombie", attack_dice=2, defense_dice=1, body_points=1, movement_speed=6),
    "Mummy": MonsterType("Mummy", attack_dice=2, defense_dice=2, body_points=1, movement_speed=6),
    "Gargoyle": MonsterType("Gargoyle", attack_dice=3, defense_dice=3, body_points=1, movement_speed=10),
}


def create_character(char_class: CharacterClass, name: Optional[str] = None) -> Character:
    """Factory function to create a character"""
    if name is None:
        name = char_class.value

    stats = CHARACTER_STATS[char_class]
    return Character(
        name=name,
        char_class=char_class,
        body_points=stats["body_points"],
        max_body_points=stats["body_points"],
        mind_points=stats["mind_points"],
        max_mind_points=stats["mind_points"],
        attack_dice=stats["attack_dice"],
        defense_dice=stats["defense_dice"],
        movement_dice=stats["movement_dice"]
    )


def create_monster(monster_name: str) -> Monster:
    """Factory function to create a monster"""
    if monster_name not in MONSTER_TYPES:
        raise ValueError(f"Unknown monster type: {monster_name}")
    return Monster(MONSTER_TYPES[monster_name])
