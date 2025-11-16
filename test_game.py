#!/usr/bin/env python3
"""
Quick test to verify game functionality
"""

from game import GameState, HeroQuestGame
from game_entities import CharacterClass, create_character
from quest import get_quest
from board import Board

def test_basic_setup():
    """Test basic game setup"""
    print("Testing basic game setup...")

    # Create game state
    state = GameState()
    assert state.board is not None
    assert len(state.characters) == 0
    print("✓ Game state created")

    # Load quest
    quest = get_quest("training")
    assert quest is not None
    print(f"✓ Quest loaded: {quest.name}")

    # Setup board
    quest.setup_board(state.board)
    assert state.board.stairs_position is not None
    assert len(state.board.monsters) > 0
    print(f"✓ Board setup complete ({len(state.board.monsters)} monsters spawned)")

    # Create character
    hero = create_character(CharacterClass.BARBARIAN, "TestHero")
    hero.position = state.board.stairs_position
    state.characters.append(hero)
    state.board.characters.append(hero)
    assert hero.body_points > 0
    print(f"✓ Character created: {hero} at position ({hero.position.x},{hero.position.y})")

    # Display board
    print("\nBoard Display Test:")
    print(state.board.display(show_all=True))

    print("\n✓ All tests passed!")
    return True

if __name__ == "__main__":
    try:
        test_basic_setup()
        print("\n" + "="*60)
        print("Game is ready to play! Run: python3 game.py")
        print("="*60)
    except Exception as e:
        print(f"\n✗ Test failed: {e}")
        import traceback
        traceback.print_exc()
