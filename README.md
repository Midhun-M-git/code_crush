# Code Crush

<div align="center">

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Game Engine](https://img.shields.io/badge/Game_Engine-Custom_2D_Grid-FF6F00?style=for-the-badge)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

</div>

An interactive, programming-themed match-3 puzzle game built in Flutter. Players align syntax tokens, language operators, and programming symbols to solve algorithmic grid challenges.

---

## Game Loop and Board Evaluation

```mermaid
graph TD
    Input[Player Swipe Gesture] --> Check[Adjacency Verification]
    Check --> Swap[Swap Tile Coordinates]
    Swap --> Eval[Matrix Pattern Match Scanner: Horizontal and Vertical]
    
    Eval --> Match{Valid 3+ Token Match?}
    Match -- Yes --> Clear[Clear Matched Tokens and Increment Score]
    Clear --> Cascade[Apply Gravity: Shift Above Tiles Downward]
    Cascade --> Refill[Generate New Syntax Tokens at Top]
    Refill --> Combo{Secondary Combo Formed?}
    Combo -- Yes --> Clear
    Combo -- No --> Idle[Wait for Next Player Input]
    
    Match -- No --> Revert[Revert Swap Animation]
    Revert --> Idle
```

---

## Features

- **Developer Syntax Tokens**: Tokens stylized as brackets, semicolons, operators, and language keywords.
- **Reactive Board Physics**: Smooth tile-swapping animations and gravity-driven cascading drops.
- **Combo Chain Multipliers**: Exponential scoring multipliers for secondary and tertiary automatic clears.
- **Level Targets**: Objective-based scoring rules with turn limits and time-attack game modes.
- **Audio and Haptics**: Responsive tactile and acoustic feedback on successful matches.

---

## Tech Stack

| Component | Technology |
| :--- | :--- |
| Application Framework | Flutter (Dart) |
| Grid Architecture | 2D Array Matrix Coordinate Engine |
| State Management | ValueNotifier / ChangeNotifier |
| Animation Engine | Flutter Implicit & Explicit AnimatedBuilder |

---

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/Midhun-M-git/code_crush.git
   cd code_crush
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the game:
   ```bash
   flutter run
   ```

---

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
