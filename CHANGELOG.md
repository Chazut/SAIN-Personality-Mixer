# 2.0.0 | Take your PMC personality mix to SPT 5

- Added an SPT 5.0 build for BepInEx 6 and SAIN 5. The SPT 4.1 build uses the same assignment logic and configuration.
- Kept the same configuration file, eight weights and effective chances display. You can copy your mix from SPT 4.1.
- Skipped reading the bot profile ID and formatting assignment messages when logging is disabled.

# 1.0.0

- Choose a percentage for each of SAIN's eight personalities in F12.
- Apply the mix to PMCs only, independently of level and equipment.
- Default mix: Normal 30%, Chad 10%, Wreckless 10%, Rat 20%, Snapping Turtle 10%, Coward 10%, Timmy 5%, GigaChad 5%.
- Display effective chances when values do not total 100.
- Keep each bot's selected personality across SAIN preset reloads while loading the new preset's behavior settings.
- Include an Enabled switch and optional assignment logging. Changes apply to new bots.

Built against SAIN 4.5.1 for SPT 4.1. Automated checks and a short solo raid test passed. The revised default mix needs longer raid testing; multiplayer has not been validated.
