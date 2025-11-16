# Hero Quest - Terminal Adventure Game

A terminal-based implementation of the classic Hero Quest board game, playable solo against an AI-controlled evil wizard.

## About

Hero Quest is an adventure game set in a land besieged by the forces of Chaos. Mentor, the mysterious sage gifted with magic, has invited four brave adventurers to take on the challenge of becoming heroes and saving the land.

This implementation brings the classic board game to your terminal with:
- Full game rules including combat, spells, treasures, and traps
- AI-controlled monsters
- Turn-based gameplay
- Multiple character classes
- Quest system

## Requirements

- Python 3.6 or higher
- No external dependencies required!

## How to Play

### Starting the Game

```bash
python3 game.py
```

or

```bash
./game.py
```

### Character Classes

Choose from four hero classes:

1. **Barbarian** - The strongest warrior
   - HP: 8, Attack: 3 dice, Defense: 2 dice
   - Best for direct combat

2. **Dwarf** - Sturdy and reliable
   - HP: 7, Attack: 2 dice, Defense: 2 dice
   - Can disarm traps with toolkit

3. **Elf** - Agile with magic abilities
   - HP: 6, Attack: 2 dice, Defense: 2 dice
   - Can cast water magic spells

4. **Wizard** - Master of magic
   - HP: 4, Attack: 1 die, Defense: 2 dice
   - Can cast powerful spells from multiple magic schools

### Game Commands

During your turn, you can use the following commands:

- `move <x> <y>` - Move to a specific position on the board
- `attack` - Attack an adjacent enemy
- `search` - Search for treasure in current room
- `search traps` - Search for traps and secret doors
- `open <x> <y>` - Open a door (or just `open` for adjacent door)
- `cast` - Cast a spell (magic users only)
- `use <item>` - Use an item or potion
- `status` - Show your character status
- `map` - Display the game board
- `help` - Show available commands
- `quit` - Exit the game

### Game Mechanics

#### Movement
- Roll dice to determine how many squares you can move
- Cannot move diagonally
- Cannot move through walls or closed doors
- Cannot move through other characters or monsters

#### Combat
- Must be adjacent to enemy (not diagonal)
- Roll attack dice - each skull is a hit
- Defender rolls defense dice - each shield blocks a hit
- Remaining skulls deal damage

#### Searching
- Cannot search if monsters are nearby
- Search for treasure to find gold, potions, or equipment
- Search for traps to reveal hidden dangers
- Each room can be searched multiple times

#### Doors
- Stand next to a door and use `open` command
- Doors remain open once opened
- Some doors are secret and must be found

#### Victory Conditions
- Complete quest objectives
- Return to stairs to escape
- At least one hero must survive

## Board Symbols

```
B = Barbarian
D = Dwarf
E = Elf
W = Wizard

g = Goblin
o = Orc
s = Skeleton
z = Zombie
m = Mummy
f = Fimir
c = Chaos Warrior
G = Gargoyle

S = Stairs
+ = Closed Door
/ = Open Door
# = Wall
. = Room Floor
: = Passage
X = Blocked
^ = Pit Trap
v = Spear Trap
* = Falling Rock Trap
```

## Game Files

- `game.py` - Main game loop and CLI interface
- `game_entities.py` - Characters, monsters, and dice system
- `board.py` - Game board and map management
- `combat.py` - Combat resolution system
- `spells.py` - Magic spell system
- `treasures.py` - Treasure and equipment system
- `ai.py` - AI for controlling monsters
- `quest.py` - Quest definitions and objectives

## Tips for Playing

1. **Barbarian**: Best for beginners - high HP and strong attacks
2. **Dwarf**: Good balance of offense and defense
3. **Elf**: Requires strategic use of spells - healing is valuable
4. **Wizard**: Challenging but powerful - protect your low HP!

5. **General Strategy**:
   - Open doors carefully - monsters may be waiting
   - Search for treasure when safe
   - Use spells wisely - they can only be used once per quest
   - Don't get surrounded by monsters
   - Remember to return to stairs to complete the quest!

## Quests

### L'Epreuve (The Trial)
The training quest - learn the basics of movement, combat, and exploration.

**Objective**: Explore the dungeon, defeat all monsters, and return to the stairs.

**Reward**: 50 gold per surviving hero

### La Crypte Oubliée (The Forgotten Crypt)
A more challenging quest with undead enemies.

**Objective**: Find the Sacred Treasure and escape.

**Reward**: 100 gold per surviving hero

## Credits

Based on the classic Hero Quest board game by Milton Bradley/Hasbro.
Rules adapted from the French version rulebook.

This is a fan-made implementation for educational and entertainment purposes.

## License

This is a non-commercial fan project. Hero Quest is a trademark of Hasbro.
