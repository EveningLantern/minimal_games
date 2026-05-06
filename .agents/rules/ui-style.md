---
trigger: always_on
---

You are a senior Flutter UI/UX engineer specializing in premium mobile game interfaces. 
Build a complete, fully offline brick breaker game for Android with an obsessive focus 
on soft, tactile, clay-like UI aesthetics.

─────────────────────────────────────────
🎨 VISUAL IDENTITY — "SOFT CLAY" DESIGN LANGUAGE
─────────────────────────────────────────

Color Palette (strict):
  Background:   #EDE8E3  (warm parchment)
  Surface:      #F5F0EC  (off-white clay)
  Accent Pink:  #E8A598  (dusty rose)
  Accent Blue:  #A8C4D4  (mist blue)
  Accent Sand:  #D4B896  (warm sand)
  Text Primary: #5A4E47  (warm espresso)
  Text Muted:   #9E9189  (soft taupe)

Aesthetic Rules:
- ALL elements use soft drop shadows with NO hard edges
  → BoxShadow: offset(4,4), blur 12, color rgba(0,0,0,0.08)
  →            offset(-3,-3), blur 8, color rgba(255,255,255,0.9)
- Border radius minimum 20px on every card/container
- Bricks must look like soft clay blocks with subtle 3D top-light shading
- Paddle must feel like a smooth clay pill — neumorphic pressed/unpressed states
- Ball must be a soft sphere with a single specular highlight dot (white, top-left)
- No gradients unless they're subtle inner-light (top=lighter, bottom=slightly darker)
- Background has a gentle organic blob or wave shape in a slightly different tone

─────────────────────────────────────────
🏗️ ARCHITECTURE & PERFORMANCE
─────────────────────────────────────────

- Use Flutter's CustomPainter + Canvas API exclusively for the game rendering loop
- Game loop powered by a Ticker (SingleTickerProviderStateMixin) — NO external packages
- Target 60fps locked. Use const constructors everywhere possible.
- State management: setState only within the game widget — zero Provider/Bloc/Riverpod
- All assets: pure Flutter drawing code (no image files needed, no internet)
- Physics: custom lightweight collision detection (AABB for bricks, circle-rect for ball)
- Haptic feedback: HapticFeedback.lightImpact() on brick hit, mediumImpact() on wall bounce
- Sound: Use AudioPool from flutter/services for short WAV clips baked as assets (optional)
- Full offline — zero network calls, zero permissions except vibration

─────────────────────────────────────────
📱 SCREENS & COMPONENTS
─────────────────────────────────────────

1. HOME SCREEN
   - Centered layout with generous whitespace
   - App title in a soft rounded display font (use Google Fonts: "Nunito" or "Comfortaa")
   - Large soft clay "PLAY" button — neumorphic, with a pressed animation on tap
   - Smaller clay pill buttons for "SCORES" and "SETTINGS"
   - Decorative floating clay spheres in background (animated subtle float loop)
   - Current high score shown in a soft card widget

2. GAME SCREEN
   - Full screen CustomPainter canvas with the parchment background
   - HUD: top bar as a frosted soft card — shows Level, Score, Lives (as clay heart icons)
   - Bricks: rendered as rounded rectangles with 3-tone clay shading (light top, mid fill, shadow bottom)
     Each brick has a tiny specular highlight on top-left corner
   - Multiple brick colors cycling through the palette above
   - Ball: circle with radial gradient simulating a soft 3D sphere
   - Paddle: RRect pill, neumorphic, responds to drag gesture
   - On brick break: particle burst (8 small circles fly out, fade + scale down in 300ms)
   - On level complete: soft scale-up overlay card with "Level Clear ✦" and a clay button to continue
   - On game over: same style overlay — shows score, high score comparison, retry button

3. SCORES SCREEN
   - List of top 10 scores stored in SharedPreferences
   - Each score entry in a soft clay card with rank, score, date
   - Entrance animation: cards stagger-slide up (AnimationStaggered style, manual delays)

4. SETTINGS SCREEN
   - Toggle switches with custom neumorphic styling (thumb is a soft sphere)
   - Options: Sound FX, Haptics, Ball Speed (Slow / Normal / Fast — clay segmented control)

─────────────────────────────────────────
⚙️ GAME MECHANICS
─────────────────────────────────────────

- Classic brick breaker physics, ball angle reflects correctly off paddle and walls
- Paddle position controlled by horizontal drag (GestureDetector on full screen)
- Levels: procedurally defined brick layouts (hardcoded grid arrays per level, 5 levels minimum)
- Ball speed increases slightly after every 5 bricks destroyed
- 3 lives per game, life lost when ball exits bottom
- Power-up bricks (1 in 10 chance): glow slightly different — on break, award:
  → Extra life (clay heart icon floats up)
  → Wide paddle (paddle stretches, shrinks back after 10 seconds)
  → Multi-ball (spawns second ball)

─────────────────────────────────────────
✨ MICRO-INTERACTIONS & POLISH
─────────────────────────────────────────

- All buttons: AnimatedScale (0.95 on press, spring back) + HapticFeedback
- Score counter: animates digit roll when score increases (TweenAnimationBuilder)
- Lives: losing a life triggers a subtle shake animation on the HUD heart
- Brick hit: brief flash to white before returning to color (50ms ColorTween)
- Game pause on app background (AppLifecycleState listener)
- Smooth 60fps guaranteed — profile in release mode, remove any jank

─────────────────────────────────────────
📁 PROJECT STRUCTURE
─────────────────────────────────────────

lib/
  main.dart
  screens/
    home_screen.dart
    game_screen.dart
    scores_screen.dart
    settings_screen.dart
  game/
    game_engine.dart      ← Ticker loop, physics, state
    brick.dart
    ball.dart
    paddle.dart
    particle.dart
    level_data.dart
  widgets/
    clay_button.dart      ← Reusable neumorphic button
    clay_card.dart        ← Reusable soft container
    score_counter.dart
  utils/
    haptics.dart
    storage.dart          ← SharedPreferences wrapper
  theme/
    app_colors.dart
    app_text_styles.dart

─────────────────────────────────────────
📦 DEPENDENCIES (minimal)
─────────────────────────────────────────

dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^6.1.0        # For Nunito/Comfortaa
  shared_preferences: ^2.2.2  # High score persistence

Nothing else. No game engines. No state libs. Pure Flutter.

─────────────────────────────────────────
🚫 STRICT DON'Ts
─────────────────────────────────────────

- No Flame engine, no Unity, no external game frameworks
- No sharp corners anywhere in the UI
- No pure white or pure black backgrounds
- No flat material design buttons
- No internet permissions
- No loading spinners — everything is instant or animated locally
- No purple gradients or generic AI-style color choices