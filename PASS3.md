# Restoration Pass 3

For this earlier build, open **s1built.restore65.bin** in a Genesis or Mega Drive emulator. See [Pass 5](PASS5.md) for the current ROM. The normal Windows build is **build.bat**. The previous 50-switch ROM is preserved in **s1built.restore50.bin**. The main build still uses the original project art. Where a mapping has no recovered graphics, the diagnostic cells come from **placeholderX.png**. No new artwork was drawn.

## Start testing

1. On the overseas title screen, enter **Up, Down, Left, Right**. After the chime, hold **A** and press **Start** to open Level Select. The restored Japanese sequence is **Up, Up, Down, Down, Left, Right, Left, Right**.
2. Highlight **Green Hill Zone Act 1**. Press **A** to select, or hold **A** and confirm with **Start**. A itself confirms a row. You can release A as soon as the menu accepts it. To start without the shortcut, release A and confirm with **Start**.
3. Press **B** in the level to enter or leave object placement. Tap **A** for the next item, **A + C** for the previous item and **C** to place one. Debug also enables the existing debug damage and revival rules. The original cheat remains available.
4. For the early physics and animation profile, hold **B** through the level title card. Release B before playing. For the shield, keep **C** held through the card with debug enabled. Neither test requires holding A through the card.

The shortcut runs only on an accepted stage row. The title resets it. The ordinary Special Stage row can also receive the shortcut. **B** and **C** on that row still select their two dedicated layout tests, which have their own controls.

## Green Hill Act 1

The new coordinates below are **test placements**. They combine evidence from different development dates. All numbers are hexadecimal. The prior boulder at X $01B0 remains.

| X | Y | ID / subtype | What to try |
|---|---|---|---|
| $00C0 | $03C0 | $1D / $00 | Stand on the switch. The surface moves two pixels. |
| $00F0 | $0378 | $02 / $00 | Wait for the X-marked hopper to turn toward you and jump. |
| $0128 | $03B0 | $05 / $00 | Watch the gate rise one pixel per tick. Stepping off pauses it. After 32 ticks it disappears. |
| $019C, $01D4, $01FC | $0370 | $03 / $00–02 | Compare the three stationary enemy test poses. Both enemy routines are harmless. |
| $0260, $0320 | $0310, $02D0 | $18 / $0D, $0E | Ride the two opposing diagonals toward the upper test route. |
| $03A0 | $0280 | $04 / $01 | Land in the recessed surface. Its contact plane is 20 pixels below the origin. |
| $0410 | $02B0 | $17 / $08 | Ride the eight logs. Only upright spikes are damaging. Existing Green Hill Act 3 helices gain the same ride behavior. |

Use debug to reach the higher tests directly. The Green Hill list also includes a display-only gate, both hole sizes, the ACT priority and column tests, an indexed X cell, the scrolling cloud and stationary scenery. The cloud uses background Z, moves half a pixel left per update and wraps by $200. The test objects keep the position where you place them.

## Other tests

| Where | Controls or behavior |
|---|---|
| Marble Zone | The last three debug entries place a 32×48 platform, a 128×64 platform and a 16×32 damaging flame. Try a side collision, landing on top and walking off. |
| Scrap Brain | Watch a Ball Hog launch on frame 2, alternate directions, and walk at $40 in 8.8 units for up to 256 updates. An edge or a step over four pixels ends the walk early. |
| A curled jump | Walls and ceilings reflect half the velocity along the contact normal. The B-held profile adds floor rebounds at normal impact speeds of at least $200. Weaker landings settle. |
| B-held profile | Check walking and running across the four angle banks. The early run threshold is $700. A complete skid plays four 55/56 pairs before the standing pose. |
| Title | The existing sprite starts at ($F8,$100), draws during its delay, and rises twelve times to Y $A0 at priority zero. |
| Debug, **Up + B** | Pose viewer. The D-pad moves the player, B changes flips, C advances, A switches between animations and raw frames, and Start resumes. Tap **A + B** together to freeze or resume. Tap **B + C** together to step a pose or move backward through raw frames. |
| Debug, **Down + B** | PHOTO studio. It freezes visible objects on the current screen and substitutes a posable player. The D-pad, B and C adjust the pose. **A** loads Act 1 of the next zone and waits for the title card. **Start returns to the title**, ending the session. |
| **ROT-Test.html** | Open directly in a browser. Pause, step, scrub angle, change zoom or save the packed $7000-byte frame. This separate model uses the supplied X and a reconstructed map, leaving the ROM's display memory alone. |

## Evidence and boundaries

- Chapter 32 describes ENEMY, FHOLE, ACT, ROT and the earlier title routine. The standalone ENEMY test still builds independently. In the main build IDs $02–03 run its enemies, $04 holds FHOLE, $05 holds the gate, $06 multiplexes ACT and scenery, and $07 holds the Marble tests. This avoids displacing the water surface or the Scrap Brain door. The flags for each unavailable test fall back to the earlier dispatch entries.
- Chapter 30 describes the ride helpers, diagonal formulas, switch, gate, patrol and missing Marble frames. The bridge combines the supplied log and spike pieces. Its exact 44-tile mapping is unresolved. The existing switch mapping is shifted back nine tiles based on the earlier tile audit. Its contact word is isolated from the retail switch array. Gate dimensions, handling of multiple contacts, full patrol wait and one shot per wait are reconstruction choices.
- The missing X graphics occupy $3E8–$3FF in Green Hill and $371–$37C in Marble. The broad Marble platform uses 12 pieces to fit this small tile range. The notes describe 10 pieces. Both platforms have flat solid tops and sides. The missing slope profiles and original flame sequences remain unknown. ACT's digit tests use X indices. The original fixed screen grids and empty stress objects are absent.
- Chapter 29 describes the projection and earlier 18-entry animation table. The reconstruction uses the retail sine table and surviving poses. It selects the walk, run, roll and skid paths in the B-held profile. Other special actions keep the existing scripts. The floor cutoff and choice of controls are test settings.
- Chapter 12 describes PHOTO. The studio uses live level backdrops and frozen visible objects in place of unavailable test planes and hand-authored shot arrangements. ROT uses the described 256×224 layout, zoom formula and column addressing. Its sampling origin, palette and bar length are approximations.

## Build and verify

Set **Pass3 = 0&CodeBook** in **sonic.asm** to rebuild Pass 2, or set **CodeBook = 0** with stock options for the retail comparison. **CB_ProtoSpawns = 0** removes the extra Green Hill Act 1 placements and the earlier demo spawns while leaving debug placement available. The original SonLVL layouts are unchanged. The Lua build regenerates **objpos/CB_ghz1_test.inc**.

Run **python -B pass3_build.py** to build in a temporary project subfolder. Use **--publish** to replace the main ROM and listing after verification. **python -B verify_restoration.py** checks the current ROM and listing. **python -B pass3_probe.py** exercises selected 68000 instructions against simulated RAM and inputs. The X-mask checks use the local Windows bitmap decoder.

The Pass 3 REV01 build is **561,354 bytes**, checksum **$4296**. SHA-256 is **d35401b5652edbdc001a1a6357561384975e0f604fc19234a647379f6e4c5e3f**. It retains 4,085 original placements, 14 earlier additions, 10 new placements and 12 paths. Pass 2 reproduced its earlier SHA-256 and stock REV01 matched the retail hash. Restored REV00 and REVXB also assembled.

The checks cover 160 stage/button combinations, the ENEMY trace, graphics destinations, bridge allocation and release, diagonal positions, switch and gate timing, hole contact, velocity projections, animation boundaries, Ball Hog movement, the title rise, cloud wrap, Marble states and PHOTO controls. Some external calls, including rendering and selected collision helpers, are simulated. Full emulator or hardware playtesting is still needed, especially for sprite limits, the elevated route, stage transitions, PHOTO and the changed movement in demos.
