# Restoration Pass 4

For this earlier pass, open **s1built.restore81.bin** in a Mega Drive or Genesis emulator. See [Pass 5](PASS5.md) for the current ROM. Set **Pass5 = 0&Pass4** before following the older build comparisons below. **s1built.restore65.bin** is the preserved Pass 3 ROM.

## First run

On the overseas title screen, enter **Up, Down, Left, Right**. After the chime, hold **A** and press **Start**. The Japanese sequence is **Up, Up, Down, Down, Left, Right, Left, Right**.

In Level Select, go to **TEST STAGE**, between SPECIAL STAGE and SOUND SELECT. Press **A** to start with debug, or **Start** alone for normal play. A can be released immediately. **B** toggles object placement in debug, **A** advances and **C** places the current object. The Pass 3 title-card controls still apply.

| Input | Result |
|---|---|
| Start or A on TEST STAGE | West start at X $0620, Y $016B. The card shows ACT 1. |
| C or A+C on TEST STAGE | East start at X $0EE0, Y $016C. The card shows ACT 2. |
| Up + Start during the test | Switch starts and begin a fresh recording. |
| Right + Start | Restart from the same position and record a new take. |
| Left + Start | Reload from the same position and replay the recorded controller input. Live control returns at the end. |
| Down + Start | Return to the title. |

Hold the direction first, then tap Start. For an easy recorder test, walk right from the west start, stop on the switch, wait for the gate to open and jump. Press **Left + Start**. The stage reloads and repeats those inputs. A replay keeps the recorded B/C title-card profile. Use **Right + Start** to record again. This is an input recorder. It does not capture video, controller two, pause timing, system timer state or a save state. Random events, debug editing and PHOTO sessions can diverge. Leaving Test Stage or starting a new take ends the session.

## What to look for

The floor is a continuous run of X tiles. Both starts share one test course with 22 demonstration placements. West of the gate is the ENEMY hopper. East of it, use the three red springs to reach raised patches at X $0800, $0B00 and $0E00. The course also contains diagonal platforms, a rideable spike bridge, both recessed-platform tests, a rolling boulder and two ACT experiments. The east start puts you between the palm and the rock, with the cloud drifting overhead. This is a sandbox with manual exit.

The original Test Stage menu text, two starting coordinates, two RAM destinations and a 4×3 top-solid patch are documented in chapters 14 and 28. The original Zone 7 art, layout, objects and demo were unavailable. This reconstruction borrows Green Hill's loader, palette, background, music and title-card letters. It builds a separate foreground from **placeholderX.png** and streams a separate object list. The route, placement coordinates, card arrangement, controls and pairing of the two starts are new. The actual Ending retains its own dispatch.

## ACT scenery

Choose **TEST STAGE** with **C** to start east. **A + C** together enables debug at that start. The three scenery objects use object $06. They have no collision. IWA is separate from the rolling boulder.

| Object | Subtype | Center X, Y | Canvas | Pieces | Test Stage tiles | Palette line |
|---|---|---|---|---|---|---|
| KUMO1 | $80 | $0F20, $0128 | 88×48 | 6 | $1CD–$1FA | 3 |
| YASHI | $83 | $0E98, $0158 | 80×80 | 8 | $000–$03A | 2 |
| IWA | $84 | $0F40, $0160 | 80×64 | 6 | $1FB–$24A | 2 |

KUMO1 starts at the listed position, moves left half a pixel per update on scroll Z and wraps by $200. The other two stay fixed. With the default switches, press **B** for debug placement and use **A** to cycle forward. From the ring, pressing **A + C** together cycles backward. Three backward steps reach the rock, four reach the palm and seven reach the cloud. Release both buttons before pressing **C** to place an object.

The Code Book describes the names and sizes at ACT.ASM lines 663–747 and the drifting cloud at 382–413. The piece layout, origins, test positions and choice of graphics banks are reconstructions. The KUMO1 and IWA graphics come directly from the supplied PNGs. Transparent margins cost no extra patterns on the cloud. All three use existing Green Hill palette colors.

YASHI reuses the level tiles. The same palm appears in Green Hill chunk $02 starting at block column 5, row 0. Its two blank padding tiles $22 and $30, column order, and repeated trunk at $39–$3A fit sprite pieces. The supplied image has one more pixel of left padding than that chunk. The mapping accounts for this without copying any palm graphics. The separate yashi2 mentioned in the notes does not have a verified layout.

The test floor uses X tiles and the test backdrop ends at tile $1CC. The alternate loading list replaces only the unused second terrain stream. The enemy slots and debug objects remain available. Regular Green Hill keeps its terrain, shows YASHI in debug and retains the X versions of KUMO1 and IWA. TREE and BOO still use X tiles in both lists.

**scenery_tiles.py** reads the three PNGs in the project root. Run **python -B scenery_tiles.py** to verify the 126-tile bank or append **--write** to repack the cloud and rock after changing those sources. **python -B pass3_build.py --publish** checks the rendered sprite entries against all 15,744 source pixels, including transparency, before replacing the ROM. The ordinary assembly build uses the packed bank directly.

Set **CB_SceneryArt = 0&Pass4&CB_Scenery** in **sonic.asm** to reproduce **s1built.restore80.bin** (checksum **$2A13**, SHA-256 **5dc1a8d6d7945604eb44fd8bfa3a195e692cc17d3afaf3536e90f522a9bf440f**).

## Rotating junction center

Select **Scrap Brain Act 1** to see the new layer at **X $0590, Y $0470** and **X $1490, Y $0170**. The center stays still while the opening moves around it. Try entering from both sides, then reverse the junction with its switch.

To see the center by itself, hold **A** when selecting the act, release it and press **B** in the level. From the ring, tap **A + C** together to go backward one entry. Pressing **A** first advances to the next item. The cursor should show the center. Release both buttons, then tap **C** in an open area to place a full junction. Press **B** to resume play.

The Code Book's Appendix K cites MAWARU.ASM lines 193 and 392-401 for a removed standalone 48x48 frame, **mawarusp17**. Lines 206-209 describe four $0A pieces at the origin. Frame $11 uses four mirrored 3x3 quadrants derived from the last four pieces of every moving frame. They reuse the nine existing SBZ wheel tiles $00 through $08. [Tile Explorer](MappingAudit/TileExplorer.html) shows the four copies of each tile under **MAWARU / Junction center**.

The fixed layer behind the moving opening is a reconstruction. The notes also mention a deleted MAWARU debug entry in EDIT.ASM. The center preview and switch 0 for debug placement are choices for this build. The center adds four sprites and one display-only object slot. With only one free slot the rim takes precedence. The original moving frames, collision, release paths and unused one-second timer remain unchanged.

Disable **CB_SceneryArt** and set **CB_JunctionCenter = 0&Pass4** in **sonic.asm** to reproduce **s1built.restore79.bin** (checksum **$6ED2**, SHA-256 **e4623abbef831affa6980afc2588a0067a9b7a8aab58ff5c1a6e5b684a07c89f**). **CB_FastJunction** controls speed separately. The SonLVL definition previews the default build.

## Changes in the regular game

| Where | Test | Evidence and reconstruction |
|---|---|---|
| Lampposts | Activate a checkpoint with rings, then lose a life. | SAVE restores the saved count and ring-life award flags. Two instructions that immediately cleared them are bypassed. |
| Scrap Brain Act 2 | In debug, inspect the barriers from X $04F0 through $0AD0. | Ten remembered monitor entries have the documented scoli sizes $11, $13, $15 or $17. They now use the invisible-wall routine. This interprets the layout comments as intended behavior. |
| Marble and Scrap Brain | Watch a Caterkiller move over uneven ground. | The old sine offset is added to the chain in a separate field. The phase delay is inferred. The next update removes the offset before following the terrain. |
| Marble | Move vertically as a bat drops. | The bat plays the flap sound when it starts and follows live player height. It levels out if it passes the player. |
| Labyrinth | Watch rising bubbles. Place the last debug entry over open ground. | The sine routine drives bubble drift. The extra Burrobot ($2D/$80) drops onto terrain before walking. Existing buried spawns remain available. |
| Star Light | Try landing on, pushing against and jumping into a circling platform. | The earlier 16-pixel solid profile uses the moving-solid routine with the previous X for carry. |
| Green Hill | Place the last two debug entries, $36/$08 or $36/$18. | They exercise upright and sideways contact damage without solid collision. The placement subtypes are new. Standard spikes keep their original behavior. |
| Marble | Place the last debug entry, $46/$05, above Y $05C0. | The brick steps down 16 pixels every 64 active updates and stops at $05C0. Existing brick types remain available. |
| Final Zone | Compare several volleys, then approach the launcher. | Four patterns cycle through twelve fixed target positions. The original table values were missing. Each reconstructed X lies inside its lane's former random range. The launcher itself has its earlier $8B contact damage. |
| Special Stage | Watch crowded edges during rotation. | Alternate frames traverse the 16×16 grid in opposite directions, including the matching coordinate pairs. This changes sprite priority under load. |

## Implementation and verification

- **PASS4.ASM** contains the RAM map builder, object list, input recorder, plasma positions and Caterkiller helper. The remaining hooks are in the corresponding assembly modules. The sixteen Pass 4 switches are grouped in **sonic.asm**. Set **Pass4 = 0&Pass3** to return to Pass 3 or **CodeBook = 0** for the retail comparison.
- Chapter 17 describes recording held-button bytes with a repeat count of frames minus one. The Test Stage adapter uses $FFC000–$FFC3FF in work RAM. The decoded GHZ block data ends at $FFBDB8 exclusive. Recorder metadata begins at $FFBFF8. The recorder splits holds at 256 frames and keeps the first 512 runs. Saturation stops capture. No cartridge writes are attempted.
- **build.bat** remains the regular build. **python -B pass3_build.py --publish** runs the staged build and the Pass 3 and 4 checks before updating the main ROM. **python -B verify_restoration.py**, **python -B pass3_probe.py** and **python -B pass4_probe.py** check an existing build.
- The default REV01 build has 81 enabled switches, 565,386 bytes and checksum **$71C2**. Its SHA-256 is **980e510be5706e73ccab680d742d56716ea4bdbd06f3dee1774c8e096b269bb9**. The 20 existing layouts still contain all 4,085 original records plus 24 previous additions, with all 12 paths preserved. The separate test list adds 22 more placements.
- The checks exercise selected compiled 68000 routines in simulated RAM, with some external calls stubbed. They cover both starts, object streaming, collision, checkpoint data, barrier conversion and respawning, repeated volleys, enemy behavior, recorder boundaries and Special Stage traversal. The junction check also runs the collision and sprite routines for both placements, both entry sides, direction changes, both exits, slot exhaustion, unloading and debug placement. They do not constitute a console playthrough. Prioritize the Test Stage camera and replay, Scrap Brain Act 2 traversal, Final Zone timing and sprite flicker on hardware or in an emulator.
