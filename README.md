# HappyHarvest

A casual 2D fruit-harvesting puzzle game built with Godot 4.

Harvest connected fruits, earn points, and keep the board from overflowing!

## Screenshots

### Main Menu

![Main Menu](assets/screenshots/menu.png)

### Gameplay

![Gameplay](assets/screenshots/gameplay.png)

### Game Over and Ranking

![Game Over and Ranking](assets/screenshots/ranking.png)

## Game Overview

- **Title:** HappyHarvest
- **Genre:** Casual Puzzle
- **Engine:** Godot 4
- **Renderer:** Compatibility
- **Platform:** PC

HappyHarvest is inspired by a classic feature-phone puzzle game, reimagined with a fruit-harvesting theme and modern 2D visuals.

## How to Play

Move the cursor to select a fruit. Harvest all connected fruits of the same type to earn points.

Plan your moves carefully and keep the board from filling up!

### Controls

| Action | Input |
|---|---|
| Move cursor (8 directions) | Q W E / A D / Z X C |
| Harvest selected fruits | Space |
| Move cursor | Mouse movement |
| Harvest fruits | Left mouse button |

The keyboard controls support all eight directions. The S key is unused.

## Game Rules

### Board

- The board consists of 8 columns and 10 rows.
- At the start of the game, fruits fill the bottom 4 rows.
- There are 6 types of fruit.

### Harvesting

- Selecting a fruit harvests all connected fruits of the same type.
- Fruits are considered connected in all 8 directions, including diagonals.
- There is no minimum group size. Even a single fruit can be harvested.
- After harvesting, fruits in each column fall downward to fill empty spaces.

### Scoring

The score is calculated from the number of harvested fruits.

If `n` fruits are harvested:

```text
Score = n × n
```

### Growth and Lineup

Harvesting fruits increases the Growth value.

For a harvest of `n` fruits, the Growth increment is:

```text
Growth increment = floor(2 × n / 3) + 1
```

When Growth reaches 6 or more, a new row is added to the board.

- All existing rows move up by one.
- A new row of fruits appears at the bottom.
- 6 Growth points are consumed.
- Additional rows are added if Growth is still 6 or higher.

### Game Over

When a new row is added, the game ends if the top row is not empty.

The objective is to keep harvesting fruits and prevent the board from overflowing.

## Menu and Ranking

The main menu provides the following options:

- **Start:** Start a new game.
- **Player Name:** Set the name used for ranking records.
- **Ranking:** View the TOP 10 high scores.
- **Reset Ranking:** Clear all ranking records.

When a game ends, players can register their name if their score qualifies for the TOP 10 ranking.

The game-over screen displays the final score and ranking information.

## Development

### Project Structure

```text
HappyHarvest/
├── assets/
│   ├── backgrounds/
│   ├── board/
│   ├── effects/
│   ├── fruits/
│   ├── fonts/
│   ├── title/
│   └── ui/
├── resources/
├── scenes/
└── scripts/
	├── board.gd
	├── board_animation.gd
	├── board_renderer.gd
	├── board_rules.gd
	└── game_config.gd
```

### Architecture

| Component | Responsibility |
|---|---|
| Board | Game state, input handling, score, and game flow |
| BoardRules | Game rules, fruit connections, and lineup logic |
| BoardRenderer | Board and fruit rendering |
| BoardAnimation | Visual animations |
| GameConfig | Configurable visual settings |

Game logic, rendering, and animation are separated to keep responsibilities clear and make the project easier to maintain.

## Development Status

### Implemented

- Main menu and navigation
- Player name registration
- TOP 10 ranking system
- Ranking reset
- 8-direction keyboard controls
- Mouse controls
- Connected fruit detection and harvesting
- Board compaction
- Growth and lineup system
- Game over detection
- Game-over screen and ranking UI
- Fruit selection preview
- Clear count display and fade-out animation
- Juice splash animation
- Fruit falling and lineup animations
- Game-over visual effects
- High score persistence

### Planned

- Sound effects and background music
- Final visual polish and testing

## License

### Source Code

The source code of HappyHarvest is licensed under the [MIT License](LICENSE).

You are free to use, modify, distribute, and sublicense the source code, including for commercial purposes, provided that the original copyright notice and license text are included.

### Visual Assets

Original visual assets created for HappyHarvest, including AI-generated images and illustrations, are dedicated to the [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/) public domain dedication, to the extent permitted by applicable law.

You are free to use, modify, and redistribute these assets, including for commercial purposes, without requiring attribution.

### Third-Party Assets

Third-party assets, such as fonts or other externally sourced materials, are not covered by the licenses above. They remain subject to their respective licenses and terms of use.
