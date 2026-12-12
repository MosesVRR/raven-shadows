# Raptor-inspired Top-Down Flight Prototype

A small top-down vertical-scrolling shooter prototype built in Godot. This is a new, original placeholder implementation inspired by the perspective and broad arcade-shooter conventions of the 1994 game *Raptor: Call of the Shadows*. It does not include extracted original game assets.

## Engine
- Project baseline: Godot 4.7-compatible project settings
- Renderer: GL Compatibility
- Viewport: 640 × 360

## Controls
- Arrow keys or WASD: move
- Space: fire

## Current prototype
- Top-down aircraft sprite, nose pointing upward
- Four-frame exhaust/prop animation
- Vertical terrain scrolling
- Basic twin projectile firing
- Simple period-inspired HUD

## Run
Open `project.godot` in Godot and press F5.

## Important
This is a visual/gameplay foundation, not a complete recreation. Terrain and aircraft artwork are original placeholder pixel art. Test locally before committing.

## Visual pass 0.4
- Replaced the placeholder aircraft with original four-frame pixel-art artwork.
- Aircraft remains top-down and nose-up; exhaust glow varies across frames.
- Sprite sheet uses four horizontal frames (48 × 64 pixels each).
- The art is original and inspired by the era/style, not extracted from Raptor.


## Visual pass 0.5 — ocean/coastline reference pass

Based on the user-provided gameplay recording (the actual gameplay portion begins at approximately 80 seconds):
- Replaced the single green-terrain look with blue-green open water and irregular reddish-brown islands.
- Added shoreline texture, small rock clusters, sea markers and coastal installations.
- Added two distinct vertically scrolling ocean segments to reduce obvious repetition.
- Moved the player aircraft lower in the playfield, leaving more forward space above it.
- Changed the placeholder header HUD to a centered orange score readout, matching the visible gameplay framing in the supplied clip.

This is an original interpretation of the reference, not extracted game art. The supplied recording also contains an intro/menu section; the environmental observations above are based on the gameplay footage around 80–178 seconds.


## Visual Foundation 0.6 — classic arcade refinement

- Replaced the softened/anti-aliased aircraft sheet with a crisp, four-frame pixel-art fighter sprite.
- Added a separate offset aircraft shadow for better separation from the water.
- Reworked the two ocean segments with restrained current lines, reef shallows, varied coastlines, foam accents and island surface detail.
- Expanded the coastal prop atlas with a radar installation, fuel/dock structure and rock formations.
- Reworked the HUD into a restrained 1990s arcade-style top rail with score, aircraft count, weapon status and a hull indicator.
- Set the project feature version to Godot 4.8 and changed stretch aspect to `keep` so the 16:9 composition is preserved when the window size differs.

The visual direction intentionally prioritizes crisp pixel clusters, a limited palette and readable silhouettes over modern effects. This is an original interpretation inspired by the era, not extracted Raptor artwork.
