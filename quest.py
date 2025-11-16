"""
Hero Quest - Quest System
Quest definitions and management
"""

from typing import List, Dict, Optional, Callable
from game_entities import Position, Monster, create_monster
from board import Board, Room


class QuestObjective:
    """Quest objective"""
    def __init__(self, description: str, check_fn: Callable):
        self.description = description
        self.check_fn = check_fn
        self.completed = False

    def check(self, game_state) -> bool:
        """Check if objective is completed"""
        if not self.completed:
            self.completed = self.check_fn(game_state)
        return self.completed


class Quest:
    """Quest definition"""
    def __init__(self, name: str, description: str, reward: int = 0):
        self.name = name
        self.description = description
        self.reward = reward
        self.objectives: List[QuestObjective] = []
        self.board_setup: Optional[Callable[[Board], None]] = None
        self.special_rules: Dict[str, any] = {}

    def add_objective(self, description: str, check_fn: Callable):
        """Add an objective to the quest"""
        self.objectives.append(QuestObjective(description, check_fn))

    def is_completed(self, game_state) -> bool:
        """Check if all objectives are completed"""
        return all(obj.check(game_state) for obj in self.objectives)

    def setup_board(self, board: Board):
        """Setup the board for this quest"""
        if self.board_setup:
            self.board_setup(board)


def create_training_quest() -> Quest:
    """
    Create the training quest - L'Epreuve
    A simple quest to learn the basics
    """
    quest = Quest(
        name="L'Epreuve (The Trial)",
        description="""
Mentor vous a convoqués pour votre première épreuve.
Vous devez explorer la forteresse, vaincre les monstres qui s'y trouvent,
et revenir vivants aux escaliers.

Objectif: Explorez toutes les salles, éliminez tous les monstres, et retournez aux escaliers.
Récompense: 50 pièces d'or par héros survivant.
        """,
        reward=50
    )

    # Objective: All monsters defeated and at least one hero back at stairs
    def check_victory(game_state):
        all_monsters_dead = all(not m.is_alive for m in game_state['monsters'])
        if not all_monsters_dead:
            return False

        # Check if any hero is at stairs
        stairs_pos = game_state['board'].stairs_position
        for char in game_state['characters']:
            if char.is_alive and char.position == stairs_pos:
                return True
        return False

    quest.add_objective("Defeat all monsters and return to stairs", check_victory)

    # Board setup function
    def setup_board(board: Board):
        """Setup a simple dungeon for training"""
        # Clear the board first
        board.rooms.clear()
        board.monsters.clear()
        board.doors.clear()

        # Create starting room (5x5) with stairs
        start_tiles = set()
        for x in range(2, 7):
            for y in range(2, 7):
                start_tiles.add(Position(x, y))
        start_room = board.add_room(start_tiles)

        # Place stairs in starting room
        board.stairs_position = Position(4, 4)
        from board import TileType
        board.set_tile(board.stairs_position, TileType.STAIRS)

        # Create a passage
        for y in range(7, 10):
            board.set_tile(Position(4, y), TileType.PASSAGE)

        # Add door between start room and passage
        board.add_door(Position(4, 7))

        # Create second room (6x4)
        room2_tiles = set()
        for x in range(2, 8):
            for y in range(10, 14):
                room2_tiles.add(Position(x, y))
        room2 = board.add_room(room2_tiles)

        # Add door to second room
        board.add_door(Position(4, 10))

        # Create third room (4x4) to the right
        for x in range(8, 11):
            board.set_tile(Position(x, 12), TileType.PASSAGE)

        board.add_door(Position(8, 12))

        room3_tiles = set()
        for x in range(11, 15):
            for y in range(10, 14):
                room3_tiles.add(Position(x, y))
        room3 = board.add_room(room3_tiles)

        board.add_door(Position(11, 12))

        # Place monsters in room 2
        goblin1 = create_monster("Goblin")
        goblin1.position = Position(3, 11)
        board.monsters.append(goblin1)
        room2.monsters.append(goblin1)

        goblin2 = create_monster("Goblin")
        goblin2.position = Position(6, 11)
        board.monsters.append(goblin2)
        room2.monsters.append(goblin2)

        # Place monsters in room 3
        orc1 = create_monster("Orc")
        orc1.position = Position(12, 11)
        board.monsters.append(orc1)
        room3.monsters.append(orc1)

        skeleton1 = create_monster("Skeleton")
        skeleton1.position = Position(13, 12)
        board.monsters.append(skeleton1)
        room3.monsters.append(skeleton1)

    quest.board_setup = setup_board

    return quest


def create_simple_quest() -> Quest:
    """
    Create a simple quest with basic dungeon layout
    """
    quest = Quest(
        name="La Crypte Oubliée (The Forgotten Crypt)",
        description="""
Une crypte ancienne a été découverte sous le village.
Des morts-vivants y rôdent. Vous devez trouver le trésor sacré
et l'extraire de la crypte.

Objectif: Trouvez le trésor sacré dans la crypte et retournez aux escaliers.
Récompense: 100 pièces d'or par héros survivant.
        """,
        reward=100
    )

    # Objective: Find sacred treasure and return to stairs
    def check_victory(game_state):
        stairs_pos = game_state['board'].stairs_position
        for char in game_state['characters']:
            if char.is_alive and char.position == stairs_pos:
                # Check if they have the sacred treasure
                if "Sacred Treasure" in char.equipment:
                    return True
        return False

    quest.add_objective("Find the Sacred Treasure and escape", check_victory)

    def setup_board(board: Board):
        """Setup the crypt dungeon"""
        # Similar to training quest but with more rooms and undead
        # This is a placeholder - you can expand this
        create_training_quest().board_setup(board)

        # Add a special treasure room
        treasure_room_tiles = set()
        for x in range(11, 15):
            for y in range(15, 18):
                treasure_room_tiles.add(Position(x, y))
        treasure_room = board.add_room(treasure_room_tiles)

        # Passage to treasure room
        for y in range(14, 15):
            board.set_tile(Position(12, y), TileType.PASSAGE)

        board.add_door(Position(12, 14))
        board.add_door(Position(12, 15))

        # Add more undead
        zombie1 = create_monster("Zombie")
        zombie1.position = Position(12, 16)
        board.monsters.append(zombie1)
        treasure_room.monsters.append(zombie1)

        mummy1 = create_monster("Mummy")
        mummy1.position = Position(13, 16)
        board.monsters.append(mummy1)
        treasure_room.monsters.append(mummy1)

    quest.board_setup = setup_board

    return quest


# Quest registry
QUESTS = {
    "training": create_training_quest(),
    "crypt": create_simple_quest(),
}


def get_quest(name: str) -> Optional[Quest]:
    """Get a quest by name"""
    return QUESTS.get(name)
