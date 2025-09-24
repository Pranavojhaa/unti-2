# Floor is Lava - Pyret Platformer Game

[![Pyret](https://img.shields.io/badge/Language-Pyret-blue.svg)](https://www.pyret.org/) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A simple 2D platformer game built in Pyret, inspired by the classic "Floor is Lava" challenge. The player controls a character jumping between scrolling platforms to avoid falling into the lava at the bottom. Score increases only when landing on platforms. Built using Pyret's Reactor library for smooth animations at 60 FPS.

## Table of Contents
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Game Mechanics](#game-mechanics)
  - [Physics and Math](#physics-and-math)
  - [Key Functions](#key-functions)
- [Screenshots](#screenshots)
- [Development](#development)
- [Contributing](#contributing)
- [License](#license)

## Features
- **Player Controls**: Jump with space/up/w/W, move left/right with a/d.
- **Scrolling Platforms**: Platforms move left, with dynamic spawning to maintain gameplay.
- **Collision Detection**: Precise landing checks for platforms and lava.
- **Scoring System**: Score increments only on successful platform landings.
- **Game Over and Restart**: Ends on lava contact; restart with r/R.
- **Smooth Animations**: 60 FPS updates with gravity and scrolling.

## Installation
1. **Pyret Environment**:
   - Use the online editor at [Pyret.org](https://www.pyret.org/).
   - Or install locally via [Pyret Installer](https://www.pyret.org/docs/install-pyret.html).

2. **Dependencies**:
   - No external packages needed—Pyret's built-in `image`, `world`, and `reactors` libraries are used.

3. **Run Locally**:
   - Copy the code into the Pyret editor.
   - Click "Run" to start the game in the browser.

## Usage
- **Controls**:
  - **Jump**: Space, Up Arrow, W (only when grounded).
  - **Move Left**: A key.
  - **Move Right**: D key.
  - **Restart**: R key after game over.

- **Objective**: Jump from platform to platform as they scroll left. Avoid falling into the red lava at the bottom. Score points by landing on platforms.

- **Example Gameplay**:
  - Start at the middle of the screen.
  - Use a/d to position under the next platform, space/up to jump.
  - Score updates on each landing (visible in top-left HUD).
  - Game over if you hit lava—press R to restart.

## Game Mechanics
### Physics and Math
The game simulates basic 2D kinematics with constant acceleration (gravity) and discrete updates per tick (1/60 second).

- **Gravity**: Downward acceleration of 0.5 pixels/tick². Velocity updates as \( v_y = v_y + g \), position as \( y = y + v_y \).
  - Jump starts with \( v_y = -10.0 \), creating a parabolic arc (peak height ≈ 100 pixels).

- **Collision Detection**: Uses Axis-Aligned Bounding Box (AABB) checks.
  - Horizontal overlap: \( |player_x - platform_x| < (platform_width / 2 + player_width / 2) \).
  - Vertical landing: Previous bottom ≤ platform top and new bottom ≥ platform top, with vy ≥ 0 (downward).
  - Tolerance of -5 pixels prevents "edge clipping."

- **Scrolling**: Platforms move left at 3 pixels/tick, spawning new ones when the rightmost is < WIDTH + spacing.
  - Random y-position: Uniform distribution between min_y (80 above lava) and max_y (HEIGHT - lava - 120).

- **Scoring**: Increments by 1 only on landing (`landing-info.found`), rewarding precise jumps.

### Key Functions
- **`init-platform(start-x)`**: Generates a platform at `start-x` with random y (above lava, below top). Uses `block` for local vars and `num-random` for variety.
- **`init-world()`**: Sets initial state: Player at center, 3 off-screen platforms, score 0, not game-over.
- **`rightmost-x(ps)`**: Recursively finds the max x in a platform list (for spawning decisions).
- **`on-platform(prev-y, new-y, new-vy, platforms)`**: Folds over platforms to check if the player is crossing one downward (landing). Returns Boolean.
- **`platform-top-if-landing(prev-y, new-y, new-vy, platforms)`**: Similar to above but returns a record `{found, top-y}` for snapping position on landing.
- **`update(w :: World)`**: Core tick function.
  - Applies gravity and checks landings/snaps y/sets vy=0.
  - Scrolls platforms, filters visible ones, spawns new if needed.
  - Detects lava hit and sets game-over.
  - Updates score on landing.
  - Clamps player x to screen.
- **`on-key(w :: World, key :: String)`**: Handles input.
  - Restart on r/R if game-over.
  - Jump on space/up/w/W (sets vy = JUMP).
  - Left/right movement with clamping.
- **`draw(w :: World)`**: Renders the scene.
  - Layers sky, lava, platforms (recursive `draw-all`), player, and HUD (score/game-over text).
- **`my-reactor` and `R.interact`**: Sets up 60 FPS loop with init, tick (`update`), key handling, and drawing.

The game loop: Reactor calls `update` for physics/math, `on-key` for input, and `draw` for visuals every 1/60 second.

## Screenshots
*(Add screenshots here in your repo, e.g., gameplay.png showing platforms, player jumping, score HUD.)*

- ![Gameplay](screenshots/gameplay.png) - Player mid-jump between platforms.

## Development
- **Language**: Pyret (functional, beginner-friendly for games).
- **Libraries**: `image` for graphics, `reactors` for animation loop.
- **Challenges**: Tuning collision tolerance (-5 pixels) for "feel"; balancing gravity (0.5) and jump (-10.0) for playable arcs.
- **Testing**: Ran in Pyret editor; adjusted constants for smooth 60 FPS.

## Contributing
1. Fork the repo.
2. Create a feature branch (`git checkout -b feature/amazing-feature`).
3. Commit changes (`git commit -m 'Add some amazing feature'`).
4. Push to branch (`git push origin feature/amazing-feature`).
5. Open a Pull Request.

## License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

*Built with ❤️ using Pyret. Questions? Open an issue!*