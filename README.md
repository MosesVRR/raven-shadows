# Raven Shadows — Visual Foundation 0.2

A 2D fixed-direction side-scrolling aircraft prototype inspired by the atmosphere of the original Raven project.

## Baseline

- Engine target: Godot 4.7
- Renderer: GL Compatibility
- Design viewport: 640 × 360
- Flight model: aircraft faces right; the landscape scrolls left.
- Visual direction: restrained 1990s-era pixel-art palette and crisp nearest-neighbour textures.

## Run

Open `project.godot` in Godot 4.7 and press **F5**.

## Controls

- Arrow keys: move the aircraft up, down, left and right.
- The aircraft remains facing right while the landscape scrolls from right to left.

## Included in this visual pass

- A generated four-frame aircraft sprite sheet with a rotating propeller.
- A custom low-resolution pixel-art landscape, scaled with nearest-neighbour filtering.
- Two adjacent background segments that loop continuously.
- A minimal period-inspired flight status strip.
- A rectangular aircraft collision shape and configurable movement/animation values.

## Notes

This is still a visual and movement prototype. It is not a faithful recreation of original game assets, aircraft specifications, levels or combat yet. The aircraft art is newly generated placeholder art and should be treated as provisional until we establish the exact reference sprite and palette.

The project has not been executed in the Godot editor in this environment. Please test locally before committing this version.
