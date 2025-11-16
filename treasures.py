"""
Hero Quest - Treasure and Search System
Treasures, potions, equipment, and search mechanics
"""

import random
from enum import Enum
from typing import Optional, List
from game_entities import Character, Monster, MONSTER_TYPES, create_monster


class TreasureType(Enum):
    """Types of treasure cards"""
    GOLD = "gold"
    POTION = "potion"
    WANDERING_MONSTER = "wandering_monster"
    TRAP = "trap"
    NOTHING = "nothing"


class Treasure:
    """Treasure card"""
    def __init__(self, treasure_type: TreasureType, value: int = 0, name: str = ""):
        self.treasure_type = treasure_type
        self.value = value  # Gold value or potion strength
        self.name = name

    def __str__(self):
        if self.treasure_type == TreasureType.GOLD:
            return f"{self.value} Gold Coins"
        elif self.treasure_type == TreasureType.POTION:
            return f"Potion: {self.name}"
        elif self.treasure_type == TreasureType.WANDERING_MONSTER:
            return "Wandering Monster!"
        elif self.treasure_type == TreasureType.TRAP:
            return "Trapped Chest!"
        else:
            return "Nothing of value"


class Potion:
    """Magic potion"""
    def __init__(self, name: str, effect: str, heal_amount: int = 0):
        self.name = name
        self.effect = effect
        self.heal_amount = heal_amount

    def use(self, character: Character) -> str:
        """Use the potion"""
        if self.heal_amount > 0:
            old_hp = character.body_points
            character.heal(self.heal_amount)
            healed = character.body_points - old_hp
            return f"{character} drinks {self.name} and heals {healed} HP!"
        else:
            return f"{character} drinks {self.name}. {self.effect}"


# Predefined potions
POTIONS = [
    Potion("Healing Potion", "Restores health", heal_amount=4),
    Potion("Potion of Strength", "Gain +1 attack dice for 3 turns", heal_amount=0),
    Potion("Potion of Defense", "Gain +1 defense dice for 3 turns", heal_amount=0),
    Potion("Potion of Speed", "Double movement for 2 turns", heal_amount=0),
]


class Equipment:
    """Equipment item"""
    def __init__(self, name: str, cost: int, effect: str, attack_bonus: int = 0,
                 defense_bonus: int = 0, allows_diagonal: bool = False):
        self.name = name
        self.cost = cost
        self.effect = effect
        self.attack_bonus = attack_bonus
        self.defense_bonus = defense_bonus
        self.allows_diagonal = allows_diagonal


# Equipment shop
EQUIPMENT_SHOP = {
    "Crossbow": Equipment("Crossbow", 200, "Ranged weapon", attack_bonus=0, allows_diagonal=False),
    "Lance": Equipment("Lance", 150, "Can attack diagonally", attack_bonus=0, allows_diagonal=True),
    "Club": Equipment("Club", 100, "Can attack diagonally", attack_bonus=0, allows_diagonal=True),
    "Dagger": Equipment("Dagger", 75, "Can attack diagonally, can be thrown", attack_bonus=0, allows_diagonal=True),
    "Chain Mail": Equipment("Chain Mail", 200, "Extra protection", defense_bonus=1),
    "Plate Armor": Equipment("Plate Armor", 400, "Heavy protection", defense_bonus=2),
    "Helmet": Equipment("Helmet", 100, "Head protection", defense_bonus=1),
    "Shield": Equipment("Shield", 150, "Shield protection", defense_bonus=1),
    "Toolkit": Equipment("Toolkit", 50, "Disarm rock traps", attack_bonus=0),
}


class TreasureDeck:
    """Deck of treasure cards"""
    def __init__(self):
        self.cards: List[Treasure] = []
        self._initialize_deck()

    def _initialize_deck(self):
        """Create the treasure deck"""
        # Gold cards (various amounts)
        for _ in range(10):
            self.cards.append(Treasure(TreasureType.GOLD, value=random.randint(20, 100), name="Gold"))

        # Potion cards
        for potion in POTIONS:
            for _ in range(2):
                self.cards.append(Treasure(TreasureType.POTION, name=potion.name))

        # Wandering monster cards
        for _ in range(3):
            self.cards.append(Treasure(TreasureType.WANDERING_MONSTER, name="Wandering Monster"))

        # Trap cards
        for _ in range(2):
            self.cards.append(Treasure(TreasureType.TRAP, name="Trapped Chest"))

        # Nothing cards
        for _ in range(3):
            self.cards.append(Treasure(TreasureType.NOTHING, name="Nothing"))

        self.shuffle()

    def shuffle(self):
        """Shuffle the deck"""
        random.shuffle(self.cards)

    def draw(self) -> Treasure:
        """Draw a treasure card"""
        if not self.cards:
            self._initialize_deck()
        return self.cards.pop()

    def return_card(self, treasure: Treasure):
        """Return a card to the deck (for wandering monsters/traps)"""
        self.cards.append(treasure)
        self.shuffle()


class SearchManager:
    """Manages searching for treasures, traps, and secret doors"""
    def __init__(self, treasure_deck: TreasureDeck):
        self.treasure_deck = treasure_deck

    def search_for_treasure(self, character: Character, room, board) -> str:
        """Search for treasure in current location"""
        # Check if room already searched
        if hasattr(room, 'treasure_searched') and room.treasure_searched:
            treasure = self.treasure_deck.draw()
        else:
            # First search in room might find special treasure
            treasure = self.treasure_deck.draw()
            if hasattr(room, 'treasure_searched'):
                room.treasure_searched = True

        result = f"{character} searches for treasure...\n"
        result += f"Found: {treasure}\n"

        if treasure.treasure_type == TreasureType.GOLD:
            character.gold += treasure.value
            result += f"{character} now has {character.gold} gold."

        elif treasure.treasure_type == TreasureType.POTION:
            # Add potion to inventory
            character.equipment.append(treasure.name)
            result += f"{treasure.name} added to inventory."

        elif treasure.treasure_type == TreasureType.WANDERING_MONSTER:
            result += "A wandering monster appears!"
            # Monster will be spawned by game manager
            self.treasure_deck.return_card(treasure)

        elif treasure.treasure_type == TreasureType.TRAP:
            # Character takes damage from trapped chest
            damage = random.randint(1, 3)
            character.take_damage(damage)
            result += f"The chest was trapped! {character} takes {damage} damage!"
            self.treasure_deck.return_card(treasure)

        return result

    def search_for_traps(self, character: Character, board, position) -> str:
        """Search for traps and secret doors"""
        result = f"{character} searches for traps and secret doors...\n"

        found_anything = False

        # Check for traps in current room
        room = board.get_room_at(position)
        if room:
            for trap_pos, trap in board.traps.items():
                if room.contains(trap_pos) and not trap.is_revealed:
                    trap.reveal()
                    result += f"Found a {trap.trap_type} trap at ({trap_pos.x}, {trap_pos.y})!\n"
                    found_anything = True

            # Check for secret doors
            for door_pos, door in board.doors.items():
                if door.is_secret and not door.is_open and room.contains(door_pos):
                    door.is_secret = False
                    result += f"Found a secret door at ({door_pos.x}, {door_pos.y})!\n"
                    found_anything = True

        if not found_anything:
            result += "Nothing found."

        return result


def get_potion(name: str) -> Optional[Potion]:
    """Get potion by name"""
    for potion in POTIONS:
        if potion.name.lower() == name.lower():
            return potion
    return None
