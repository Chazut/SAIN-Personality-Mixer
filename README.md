# SAIN Personality Mixer

![SAIN Personality Mixer](https://raw.githubusercontent.com/Chazut/SAIN-Personality-Mixer/main/assets/branding/SAIN-Personality-Mixer-logo-preview.png)

Choose the chance of each SAIN personality for PMCs, regardless of their level or equipment. Version **2.0.0** uses the same assignment logic on SPT 4.1 and 5.0.

## Why I made this

SAIN uses level and equipment when assigning personalities. At higher levels, this can mean lots of Chads and less variety, depending on your preset.

I wanted to keep a mix of aggressive, cautious and inexperienced PMCs throughout a playthrough. This also brings more variety to ORBIT, which uses SAIN personalities to shape bot behavior. **ORBIT is optional.**

## Install

Download the ZIP for your SPT version. Install SAIN and its dependencies first.

| SPT | Required SAIN | ZIP suffix |
|---|---|---|
| 4.1.x | 4.5.1 or later for SPT 4.1 | SPT-4.1.zip |
| 5.0.x | SAIN 5 for SPT 5 | SPT-5.0.zip |

Both builds use the same settings. To keep your mix when moving to SPT 5, copy the file
**BepInEx/config/com.chazut.sainpersonalitymixer.cfg** to the same location in the new installation while the game is closed.

1. Extract the mod ZIP into your SPT folder.
2. Open the configuration manager (**F1** or **F12**, depending on your settings) and adjust the chances under **SAIN Personality Mixer**.
3. Start a new raid to see your mix in action.

The DLL belongs in `BepInEx/plugins/SAINPersonalityMixer/`.

### Fika

- **Without headless:** install and configure the mod on the raid host's game.
- **With headless:** install it alongside SAIN on the headless client. Its settings control the mix.
- Joining players don't need it for personality assignment, unless your server requires it.

To configure a headless client, set your mix in your regular game, close the game and headless, then copy `BepInEx/config/com.chazut.sainpersonalitymixer.cfg` to the same folder in the headless installation. [Headless configuration guide](https://wiki.project-fika.com/faqandguides/headless-client-faq-and-common-issues/configure-mods-for-the-headless-client).

*Fika multiplayer has not been validated in-game yet.*

## Default mix

| Personality | Chance |
|---|---:|
| Normal | 30% |
| Chad | 10% |
| Wreckless | 10% |
| Rat | 20% |
| Snapping Turtle | 10% |
| Coward | 10% |
| Timmy | 5% |
| GigaChad | 5% |

Keep the total at 100 for percentages, or let the mod balance it automatically. **Effective chances** shows the result. Zero excludes a personality. Setting all chances to zero restores SAIN's normal assignment for new bots.

## Good to know

- **PMCs only.** Scavs, bosses and other bots keep their usual SAIN assignment.
- Your SAIN preset still controls combat behavior. The mixer only chooses the personality.
- For PMCs, the mix takes priority over SAIN's forced personalities and nickname rules, including those from Twitch Players. Disable the mixer to let SAIN choose again for new PMCs.
- Each PMC gets a random roll, so one raid won't necessarily match the percentages.
- Changes apply to new bots. Existing bots keep their personality.

To uninstall, close the game and remove the `SAINPersonalityMixer` plugin folder.

[Changelog](https://github.com/Chazut/SAIN-Personality-Mixer/blob/main/CHANGELOG.md) · [Build instructions](https://github.com/Chazut/SAIN-Personality-Mixer/blob/main/DEVELOPMENT.md) · [MIT License](https://github.com/Chazut/SAIN-Personality-Mixer/blob/main/LICENSE)
