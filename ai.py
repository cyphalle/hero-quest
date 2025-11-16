"""
Hero Quest - AI System
AI for controlling monsters (evil wizard)
"""

import random
from typing import List, Optional, Tuple
from game_entities import Monster, Character, Position


class MonsterAI:
    """AI for controlling monsters"""

    @staticmethod
    def select_target(monster: Monster, characters: List[Character], board) -> Optional[Character]:
        """
        Select best target for monster to attack
        Prioritizes:
        1. Adjacent characters (can attack immediately)
        2. Visible characters (can move toward)
        3. Weakest character (lowest HP)
        """
        if not monster.is_alive or monster.position is None:
            return None

        # Filter to alive characters
        alive_chars = [c for c in characters if c.is_alive and c.position is not None]
        if not alive_chars:
            return None

        # Check for adjacent targets
        adjacent_targets = []
        for char in alive_chars:
            if monster.position.is_adjacent_to(char.position):
                adjacent_targets.append(char)

        if adjacent_targets:
            # Attack weakest adjacent target
            return min(adjacent_targets, key=lambda c: c.body_points)

        # Check for visible targets
        visible_targets = []
        for char in alive_chars:
            if board.is_visible(monster.position, char.position):
                visible_targets.append(char)

        if visible_targets:
            # Target weakest visible character
            return min(visible_targets, key=lambda c: c.body_points)

        # No visible targets, pick random
        return random.choice(alive_chars)

    @staticmethod
    def get_move_towards(monster: Monster, target_pos: Position, board) -> Optional[Position]:
        """
        Get next move position to move towards target
        Uses simple pathfinding
        """
        if monster.position == target_pos:
            return None

        # Get path to target
        path = board.get_path(monster.position, target_pos)

        if path and len(path) > 1:
            # Move along path (up to movement speed)
            move_distance = min(monster.movement_speed, len(path) - 1)
            next_pos = path[move_distance]

            # Make sure we can actually move there
            if not board.is_occupied(next_pos):
                return next_pos

        # Try to move closer using adjacent positions
        best_pos = None
        best_distance = float('inf')

        for adj_pos in monster.position.get_adjacent_positions():
            if board.can_move_to(monster, adj_pos):
                distance = adj_pos.distance_to(target_pos)
                if distance < best_distance:
                    best_distance = distance
                    best_pos = adj_pos

        return best_pos

    @staticmethod
    def decide_action(monster: Monster, characters: List[Character], board) -> Tuple[str, Optional[Position], Optional[Character]]:
        """
        Decide what action monster should take
        Returns: (action_type, move_position, target_character)
        action_type: "attack", "move", "wait"
        """
        target = MonsterAI.select_target(monster, characters, board)

        if target is None:
            return ("wait", None, None)

        # Check if we can attack
        if monster.position.is_adjacent_to(target.position):
            return ("attack", None, target)

        # Try to move towards target
        move_pos = MonsterAI.get_move_towards(monster, target.position, board)

        if move_pos:
            # Check if we'll be adjacent after moving
            if move_pos.is_adjacent_to(target.position):
                return ("move_and_attack", move_pos, target)
            else:
                return ("move", move_pos, None)

        return ("wait", None, None)


class WizardAI:
    """AI controller for evil wizard (manages all monsters)"""

    def __init__(self):
        self.monster_ai = MonsterAI()

    def take_turn(self, monsters: List[Monster], characters: List[Character], board, combat_system) -> List[str]:
        """
        Take turn for all monsters
        Returns list of action messages
        """
        messages = []
        messages.append("\n=== Evil Wizard's Turn ===")

        # Get all alive monsters
        alive_monsters = [m for m in monsters if m.is_alive and m.position is not None]

        if not alive_monsters:
            messages.append("No monsters to move.")
            return messages

        # Shuffle to randomize order
        random.shuffle(alive_monsters)

        for monster in alive_monsters:
            action, move_pos, target = self.monster_ai.decide_action(monster, characters, board)

            if action == "wait":
                messages.append(f"{monster} waits.")

            elif action == "move":
                old_pos = monster.position
                monster.position = move_pos
                messages.append(f"{monster} moves from ({old_pos.x},{old_pos.y}) to ({move_pos.x},{move_pos.y})")

            elif action == "attack":
                # Attack without moving
                combat_system.attack(monster, target)
                messages.append(combat_system.get_last_combat_log())

            elif action == "move_and_attack":
                # Move then attack
                old_pos = monster.position
                monster.position = move_pos
                messages.append(f"{monster} moves from ({old_pos.x},{old_pos.y}) to ({move_pos.x},{move_pos.y})")

                combat_system.attack(monster, target)
                messages.append(combat_system.get_last_combat_log())

        return messages
