#!/usr/bin/env python3
"""
Hero Quest - Main Game
CLI interface and game loop
"""

import sys
from typing import List, Optional
from game_entities import (
    Character, CharacterClass, create_character, Dice, Position, Monster
)
from board import Board, TileType
from combat import Combat
from spells import initialize_wizard_spells, initialize_elf_spells
from treasures import TreasureDeck, SearchManager, get_potion
from ai import WizardAI
from quest import get_quest, Quest


class GameState:
    """Manages the overall game state"""
    def __init__(self):
        self.board = Board()
        self.characters: List[Character] = []
        self.current_character_index = 0
        self.quest: Optional[Quest] = None
        self.treasure_deck = TreasureDeck()
        self.search_manager = SearchManager(self.treasure_deck)
        self.combat_system = Combat()
        self.wizard_ai = WizardAI()
        self.game_over = False
        self.victory = False

    def get_current_character(self) -> Optional[Character]:
        """Get the character whose turn it is"""
        alive_chars = [c for c in self.characters if c.is_alive]
        if not alive_chars:
            return None
        return alive_chars[self.current_character_index % len(alive_chars)]

    def next_turn(self):
        """Advance to next character's turn"""
        alive_chars = [c for c in self.characters if c.is_alive]
        if not alive_chars:
            self.game_over = True
            return

        self.current_character_index = (self.current_character_index + 1) % len(alive_chars)

        # After all characters have moved, it's the wizard's turn
        if self.current_character_index == 0:
            self.wizard_turn()

    def wizard_turn(self):
        """Execute the evil wizard's turn"""
        print("\n" + "=" * 60)
        messages = self.wizard_ai.take_turn(
            self.board.monsters,
            self.characters,
            self.board,
            self.combat_system
        )
        for msg in messages:
            print(msg)
        print("=" * 60)

        # Check if all heroes are dead
        if all(not c.is_alive for c in self.characters):
            self.game_over = True
            print("\nAll heroes have fallen! The evil wizard wins!")

    def check_victory(self):
        """Check if quest objectives are complete"""
        if self.quest:
            game_state = {
                'board': self.board,
                'characters': self.characters,
                'monsters': self.board.monsters
            }
            if self.quest.is_completed(game_state):
                self.victory = True
                self.game_over = True
                print("\n" + "=" * 60)
                print("VICTORY! Quest completed!")
                print(f"Each surviving hero receives {self.quest.reward} gold!")
                print("=" * 60)
                for char in self.characters:
                    if char.is_alive:
                        char.gold += self.quest.reward


class HeroQuestGame:
    """Main game controller"""
    def __init__(self):
        self.state = GameState()

    def setup_game(self):
        """Setup a new game"""
        print("=" * 60)
        print("         HERO QUEST - Aventure dans les Ténèbres")
        print("=" * 60)
        print()

        # Select quest
        print("Available Quests:")
        print("  1. L'Epreuve (Training)")
        print("  2. La Crypte Oubliée")
        print()

        quest_choice = input("Choose quest (1-2): ").strip()
        if quest_choice == "2":
            self.state.quest = get_quest("crypt")
        else:
            self.state.quest = get_quest("training")

        print()
        print(self.state.quest.description)
        print()

        # Setup board
        self.state.quest.setup_board(self.state.board)

        # Select characters
        print("Select your hero:")
        print("  1. Barbarian (8 HP, 3 Attack, 2 Defense)")
        print("  2. Dwarf (7 HP, 2 Attack, 2 Defense)")
        print("  3. Elf (6 HP, 2 Attack, 2 Defense, Magic)")
        print("  4. Wizard (4 HP, 1 Attack, 2 Defense, Powerful Magic)")
        print()

        char_choice = input("Choose hero (1-4): ").strip()
        char_classes = {
            "1": CharacterClass.BARBARIAN,
            "2": CharacterClass.DWARF,
            "3": CharacterClass.ELF,
            "4": CharacterClass.WIZARD
        }

        char_class = char_classes.get(char_choice, CharacterClass.BARBARIAN)
        hero = create_character(char_class)

        # Initialize spells for magic users
        if char_class == CharacterClass.WIZARD:
            hero.spells = ["Heal Body", "Rock Skin", "Pass Through Rock",
                          "Speed", "Genie", "Tempest",
                          "Ball of Flame", "Fire of Wrath", "Sleep"]
        elif char_class == CharacterClass.ELF:
            hero.spells = ["Healing Water", "Water of Strength", "Courage"]

        # Place hero at stairs
        hero.position = self.state.board.stairs_position
        self.state.characters.append(hero)
        self.state.board.characters.append(hero)

        print(f"\nYou are playing as {hero}!")
        print()

    def display_status(self):
        """Display current game status"""
        print("\n" + "-" * 60)
        current = self.state.get_current_character()
        if current:
            print(f"Current Turn: {current}")
            print(f"HP: {current.body_points}/{current.max_body_points}  " +
                  f"Mind: {current.mind_points}/{current.max_mind_points}  " +
                  f"Gold: {current.gold}")
            print(f"Position: ({current.position.x}, {current.position.y})")
        print("-" * 60)

    def display_board(self):
        """Display the game board"""
        print(self.state.board.display(show_all=False))
        print()
        print("Legend: B=Barbarian D=Dwarf E=Elf W=Wizard")
        print("        g=Goblin o=Orc s=Skeleton z=Zombie m=Mummy")
        print("        S=Stairs +=Door(closed) /=Door(open) #=Wall .=Floor")

    def display_help(self):
        """Display available commands"""
        print("\nAvailable Commands:")
        print("  move <x> <y>   - Move to position")
        print("  attack         - Attack adjacent enemy")
        print("  search         - Search for treasure")
        print("  search traps   - Search for traps/secret doors")
        print("  cast           - Cast a spell (magic users only)")
        print("  use <item>     - Use an item/potion")
        print("  open <x> <y>   - Open door at position")
        print("  status         - Show character status")
        print("  map            - Show game board")
        print("  help           - Show this help")
        print("  quit           - Quit game")

    def handle_move(self, character: Character, args: List[str]):
        """Handle movement command"""
        if len(args) < 2:
            print("Usage: move <x> <y>")
            return False

        try:
            target_x = int(args[0])
            target_y = int(args[1])
            target_pos = Position(target_x, target_y)
        except ValueError:
            print("Invalid coordinates!")
            return False

        # Check if adjacent to monster
        for monster in self.state.board.monsters:
            if monster.is_alive and monster.position.is_adjacent_to(character.position):
                print(f"Cannot move! {monster} is blocking you. You must fight or wait.")
                return False

        # Roll movement
        movement = Dice.roll_movement(character.movement_dice)
        print(f"Movement roll: {movement}")

        # Calculate path
        path = self.state.board.get_path(character.position, target_pos)

        if not path:
            print("No path to that location!")
            return False

        # Check if we have enough movement
        if len(path) - 1 > movement:
            print(f"Not enough movement! Need {len(path)-1}, have {movement}")
            return False

        # Move along path
        for pos in path[1:]:
            if self.state.board.is_occupied(pos):
                print(f"Path blocked at ({pos.x}, {pos.y})!")
                return False

        # Execute move
        old_pos = character.position
        character.position = target_pos
        print(f"{character} moves from ({old_pos.x},{old_pos.y}) to ({target_pos.x},{target_pos.y})")

        # Check for traps
        if target_pos in self.state.board.traps:
            trap = self.state.board.traps[target_pos]
            if not trap.is_revealed:
                trap.reveal()
                damage = Dice.roll_movement(1)
                character.take_damage(damage)
                print(f"TRAP! {character} takes {damage} damage!")

        return True

    def handle_attack(self, character: Character):
        """Handle attack command"""
        # Find adjacent monsters
        adjacent_monsters = []
        for monster in self.state.board.monsters:
            if monster.is_alive and monster.position.is_adjacent_to(character.position):
                adjacent_monsters.append(monster)

        if not adjacent_monsters:
            print("No adjacent enemies to attack!")
            return False

        # If multiple, let player choose
        if len(adjacent_monsters) > 1:
            print("Choose target:")
            for i, monster in enumerate(adjacent_monsters):
                print(f"  {i+1}. {monster} at ({monster.position.x},{monster.position.y})")
            choice = input("Target (1-{}): ".format(len(adjacent_monsters))).strip()
            try:
                target = adjacent_monsters[int(choice) - 1]
            except (ValueError, IndexError):
                print("Invalid choice!")
                return False
        else:
            target = adjacent_monsters[0]

        # Execute attack
        self.state.combat_system.attack(character, target)
        print(self.state.combat_system.get_last_combat_log())

        return True

    def handle_search(self, character: Character, args: List[str]):
        """Handle search command"""
        # Check for adjacent monsters
        for monster in self.state.board.monsters:
            if monster.is_alive and (
                monster.position.is_adjacent_to(character.position) or
                self.state.board.get_room_at(character.position) == self.state.board.get_room_at(monster.position)
            ):
                print("Cannot search while monsters are nearby!")
                return False

        if args and args[0].lower() == "traps":
            # Search for traps/secret doors
            result = self.state.search_manager.search_for_traps(
                character, self.state.board, character.position
            )
            print(result)
        else:
            # Search for treasure
            room = self.state.board.get_room_at(character.position)
            result = self.state.search_manager.search_for_treasure(
                character, room, self.state.board
            )
            print(result)

        return True

    def handle_open_door(self, character: Character, args: List[str]):
        """Handle door opening"""
        if len(args) < 2:
            # Try to open adjacent door
            for adj_pos in character.position.get_adjacent_positions():
                if adj_pos in self.state.board.doors:
                    self.state.board.open_door(adj_pos)
                    print(f"Door at ({adj_pos.x},{adj_pos.y}) opened!")
                    return True
            print("No adjacent door found!")
            return False

        try:
            door_x = int(args[0])
            door_y = int(args[1])
            door_pos = Position(door_x, door_y)
        except ValueError:
            print("Invalid coordinates!")
            return False

        if self.state.board.open_door(door_pos):
            print(f"Door at ({door_pos.x},{door_pos.y}) opened!")
            return True
        else:
            print("No door at that location!")
            return False

    def process_command(self, command: str) -> bool:
        """
        Process a player command
        Returns True if turn should end
        """
        parts = command.strip().lower().split()
        if not parts:
            return False

        cmd = parts[0]
        args = parts[1:]

        character = self.state.get_current_character()
        if not character:
            return False

        if cmd == "help":
            self.display_help()
            return False

        elif cmd == "quit":
            print("Thanks for playing!")
            sys.exit(0)

        elif cmd == "status":
            self.display_status()
            return False

        elif cmd == "map":
            self.display_board()
            return False

        elif cmd == "move":
            return self.handle_move(character, args)

        elif cmd == "attack":
            return self.handle_attack(character)

        elif cmd == "search":
            return self.handle_search(character, args)

        elif cmd == "open":
            return self.handle_open_door(character, args)

        elif cmd == "use":
            if args:
                item_name = " ".join(args)
                if item_name in character.equipment:
                    potion = get_potion(item_name)
                    if potion:
                        print(potion.use(character))
                        character.equipment.remove(item_name)
                        return True
                    else:
                        print(f"Cannot use {item_name}")
                else:
                    print(f"You don't have {item_name}")
            return False

        else:
            print(f"Unknown command: {cmd}. Type 'help' for available commands.")
            return False

    def game_loop(self):
        """Main game loop"""
        self.display_board()
        self.display_help()

        while not self.state.game_over:
            self.display_status()

            current = self.state.get_current_character()
            if not current:
                break

            command = input(f"\n{current.name}> ").strip()

            if not command:
                continue

            # Process command
            end_turn = self.process_command(command)

            if end_turn:
                self.state.next_turn()
                self.state.check_victory()
                if not self.state.game_over:
                    self.display_board()

        # Game over
        if self.state.victory:
            print("\nCongratulations! You have completed the quest!")
        else:
            print("\nGame Over!")

    def run(self):
        """Run the game"""
        try:
            self.setup_game()
            self.game_loop()
        except KeyboardInterrupt:
            print("\n\nGame interrupted. Thanks for playing!")
        except Exception as e:
            print(f"\n\nError: {e}")
            import traceback
            traceback.print_exc()


def main():
    """Main entry point"""
    game = HeroQuestGame()
    game.run()


if __name__ == "__main__":
    main()
