"""
Hero Quest - Board System
Board representation, rooms, doors, and navigation
"""

from enum import Enum
from typing import Dict, List, Optional, Set, Tuple
from game_entities import Position, Character, Monster


class TileType(Enum):
    """Types of tiles on the board"""
    WALL = "#"
    ROOM = "."
    PASSAGE = ":"
    DOOR_CLOSED = "+"
    DOOR_OPEN = "/"
    STAIRS = "S"
    BLOCKED = "X"
    TRAP_PIT = "^"
    TRAP_SPEAR = "v"
    TRAP_FALLING_ROCK = "*"
    SECRET_DOOR = "="
    TREASURE = "T"


class Door:
    """Represents a door on the board"""
    def __init__(self, position: Position):
        self.position = position
        self.is_open = False
        self.is_secret = False

    def open(self):
        """Open the door"""
        self.is_open = True


class Trap:
    """Represents a trap on the board"""
    def __init__(self, position: Position, trap_type: str):
        self.position = position
        self.trap_type = trap_type  # "pit", "spear", "falling_rock"
        self.is_revealed = False
        self.is_disarmed = False

    def reveal(self):
        """Reveal the trap"""
        self.is_revealed = True

    def disarm(self):
        """Disarm the trap"""
        self.is_disarmed = True


class Room:
    """Represents a room on the board"""
    def __init__(self, room_id: int, tiles: Set[Position]):
        self.room_id = room_id
        self.tiles = tiles
        self.monsters: List[Monster] = []
        self.treasure_searched = False
        self.doors_searched = False

    def contains(self, position: Position) -> bool:
        """Check if position is in this room"""
        return position in self.tiles


class Board:
    """Game board representation"""
    def __init__(self, width: int = 26, height: int = 20):
        self.width = width
        self.height = height
        self.grid: Dict[Position, TileType] = {}
        self.characters: List[Character] = []
        self.monsters: List[Monster] = []
        self.doors: Dict[Position, Door] = {}
        self.traps: Dict[Position, Trap] = {}
        self.rooms: List[Room] = []
        self.stairs_position: Optional[Position] = None

        # Initialize with walls
        for x in range(width):
            for y in range(height):
                self.grid[Position(x, y)] = TileType.WALL

    def set_tile(self, position: Position, tile_type: TileType):
        """Set a tile type at position"""
        if self.is_valid_position(position):
            self.grid[position] = tile_type

    def get_tile(self, position: Position) -> Optional[TileType]:
        """Get tile type at position"""
        return self.grid.get(position)

    def is_valid_position(self, position: Position) -> bool:
        """Check if position is within board bounds"""
        return 0 <= position.x < self.width and 0 <= position.y < self.height

    def is_walkable(self, position: Position) -> bool:
        """Check if position can be walked on"""
        if not self.is_valid_position(position):
            return False

        tile = self.get_tile(position)
        if tile in [TileType.WALL, TileType.BLOCKED, TileType.DOOR_CLOSED]:
            return False

        # Secret doors are walls until revealed
        if position in self.doors and self.doors[position].is_secret and not self.doors[position].is_open:
            return False

        return tile in [TileType.ROOM, TileType.PASSAGE, TileType.DOOR_OPEN, TileType.STAIRS,
                       TileType.TRAP_PIT, TileType.TRAP_SPEAR, TileType.TRAP_FALLING_ROCK]

    def is_occupied(self, position: Position) -> bool:
        """Check if position is occupied by a character or monster"""
        for char in self.characters:
            if char.position == position and char.is_alive:
                return True
        for monster in self.monsters:
            if monster.position == position and monster.is_alive:
                return True
        return False

    def get_character_at(self, position: Position) -> Optional[Character]:
        """Get character at position"""
        for char in self.characters:
            if char.position == position and char.is_alive:
                return char
        return None

    def get_monster_at(self, position: Position) -> Optional[Monster]:
        """Get monster at position"""
        for monster in self.monsters:
            if monster.position == position and monster.is_alive:
                return monster
        return None

    def add_door(self, position: Position, is_secret: bool = False):
        """Add a door at position"""
        door = Door(position)
        door.is_secret = is_secret
        self.doors[position] = door
        if is_secret:
            self.set_tile(position, TileType.SECRET_DOOR)
        else:
            self.set_tile(position, TileType.DOOR_CLOSED)

    def open_door(self, position: Position) -> bool:
        """Open a door at position"""
        if position in self.doors:
            self.doors[position].open()
            self.set_tile(position, TileType.DOOR_OPEN)
            return True
        return False

    def add_trap(self, position: Position, trap_type: str):
        """Add a trap at position"""
        trap = Trap(position, trap_type)
        self.traps[position] = trap

    def add_room(self, tiles: Set[Position]) -> Room:
        """Add a room to the board"""
        room = Room(len(self.rooms), tiles)
        self.rooms.append(room)
        for tile in tiles:
            self.set_tile(tile, TileType.ROOM)
        return room

    def get_room_at(self, position: Position) -> Optional[Room]:
        """Get room at position"""
        for room in self.rooms:
            if room.contains(position):
                return room
        return None

    def is_visible(self, from_pos: Position, to_pos: Position) -> bool:
        """
        Check if to_pos is visible from from_pos
        - Same room: always visible
        - Different room/passage: visible if straight line uninterrupted
        """
        # Check if in same room
        from_room = self.get_room_at(from_pos)
        to_room = self.get_room_at(to_pos)

        if from_room and to_room and from_room == to_room:
            return True

        # Check line of sight
        return self.has_line_of_sight(from_pos, to_pos)

    def has_line_of_sight(self, from_pos: Position, to_pos: Position) -> bool:
        """
        Check if there's a clear line of sight between positions
        Uses Bresenham's line algorithm
        """
        x0, y0 = from_pos.x, from_pos.y
        x1, y1 = to_pos.x, to_pos.y

        dx = abs(x1 - x0)
        dy = abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx - dy

        x, y = x0, y0

        while True:
            if x == x1 and y == y1:
                return True

            pos = Position(x, y)
            tile = self.get_tile(pos)

            # Check for obstacles (excluding start position)
            if pos != from_pos:
                if tile == TileType.WALL or tile == TileType.DOOR_CLOSED or tile == TileType.BLOCKED:
                    return False
                # Check for secret doors that are closed
                if pos in self.doors and not self.doors[pos].is_open:
                    return False

            e2 = 2 * err
            if e2 > -dy:
                err -= dy
                x += sx
            if e2 < dx:
                err += dx
                y += sy

    def can_move_to(self, entity, position: Position) -> bool:
        """Check if an entity can move to a position"""
        if not self.is_valid_position(position):
            return False
        if not self.is_walkable(position):
            return False
        if self.is_occupied(position):
            return False
        return True

    def get_path(self, from_pos: Position, to_pos: Position) -> Optional[List[Position]]:
        """
        Find a path from from_pos to to_pos using BFS
        Returns None if no path exists
        """
        if from_pos == to_pos:
            return [from_pos]

        visited = {from_pos}
        queue = [(from_pos, [from_pos])]

        while queue:
            current, path = queue.pop(0)

            for next_pos in current.get_adjacent_positions():
                if next_pos in visited:
                    continue
                if not self.is_walkable(next_pos):
                    continue

                visited.add(next_pos)
                new_path = path + [next_pos]

                if next_pos == to_pos:
                    return new_path

                queue.append((next_pos, new_path))

        return None

    def display(self, show_all: bool = False) -> str:
        """
        Display the board as ASCII art
        If show_all is False, only show what's visible to characters
        """
        lines = []

        # Header
        lines.append("  " + "".join(str(i % 10) for i in range(self.width)))

        for y in range(self.height):
            row = f"{y:2} "
            for x in range(self.width):
                pos = Position(x, y)
                char = self._get_display_char(pos, show_all)
                row += char
            lines.append(row)

        return "\n".join(lines)

    def _get_display_char(self, position: Position, show_all: bool) -> str:
        """Get display character for a position"""
        # Check for characters
        char = self.get_character_at(position)
        if char:
            if char.char_class.name == "BARBARIAN":
                return "B"
            elif char.char_class.name == "DWARF":
                return "D"
            elif char.char_class.name == "ELF":
                return "E"
            elif char.char_class.name == "WIZARD":
                return "W"

        # Check for monsters
        monster = self.get_monster_at(position)
        if monster:
            # Use first letter of monster name
            return monster.name[0].lower()

        # Check for traps (if revealed)
        if position in self.traps and self.traps[position].is_revealed:
            trap = self.traps[position]
            if trap.trap_type == "pit":
                return TileType.TRAP_PIT.value
            elif trap.trap_type == "spear":
                return TileType.TRAP_SPEAR.value
            elif trap.trap_type == "falling_rock":
                return TileType.TRAP_FALLING_ROCK.value

        # Get tile type
        tile = self.get_tile(position)
        if tile:
            return tile.value

        return " "
