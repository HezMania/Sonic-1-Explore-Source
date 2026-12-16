# Restoration review and playtest guide

## Current build

[Restoration Pass 5](PASS5.md) adds seven switches and brings the Test Stage to 25 placements. The 20 normal layouts and 12 paths retain the Pass 4 contents. The [tile inspector](MappingAudit/TestStageTiles.html) shows the current Test Stage graphics allocations.

## Pass 4 baseline

[Restoration Pass 4](PASS4.md) has 79 enabled options, the 4,109 placements from [Pass 3](PASS3.md), and a separate 20-object Test Stage. In Level Select, **A** or **A + Start** enables debug on a valid stage. Use **Start** alone for normal play. The earlier pass notes and their test results are preserved below.

## What this ROM represents

This build combines the supplied REV01 disassembly, the previous restoration and material described in the local CodeBook notes. Some ideas were cut at different dates. No single historical build is known to contain this combination. Matching retail bytes verifies the underlying disassembly. It cannot authenticate unused code, original comments, or a specific prototype.

The Pass 2 REV01 build kept all **23 previous switches** and added **27 more**. The total includes earlier tuning values, debug functions, and two fixes for unreachable Labyrinth boss behavior. The game has 4,099 object placements across 20 layouts. It retains 4,085 original records in order, 14 additions and all 12 original paths.

## Second pass playtest

### Special Stages

Use the overseas level select sequence below. Highlight **SPECIAL STAGE** and choose one of the following buttons.

| Button | What loads |
|---|---|
| B | Earlier 36 by 36 layout, centered with a 14-cell margin |
| C | 64 by 64 test field |
| A or Start | Ordinary selection from the six regular stages |

In either test, hold A to subtract 2 from the signed rotation speed each tick, or B to add 2. Start stops rotation. C jumps. Tap Up to reload. **Down + Start returns to the Sega screen.** Crossing the edge resets the field. The two tests never advance the regular stage index, award emeralds or enter the results screen. In a regular stage, hold Up on a GOAL block to retry that layout with zero rings. The ordinary GOAL and emerald exits remain available. Retrying rebuilds pickups and keeps rewards already earned.

Both grids come from the text in chapter 26, SPRSCR.LIB 396-503 and 507-636. The assembler reads their uncompressed values from sslayout/CodeBook.asm. The early map's original block meanings and start positions were unavailable. Values 1 through 22 use the corresponding wall graphics in the shipped renderer. Empty starting areas, edge handling, the input assignments for entering and leaving, the rotation limit of plus or minus $100 and the retry shortcut are reconstruction choices. SPACT 130-144 documents the rotation buttons. Lines 226-248, 278-290 and 334-341 describe the reversal speed, jump cap and test loop.

### Movement and debug controls

Hold **B** through the level title card to request the earlier movement values for that load. The game samples the selection again after a death or act change. Normal demos skip this choice. The values in chapters 16 and 29 come from several experiments. Their combination here is an option for comparison.

| Quantity | Usual | Hold B at load |
|---|---|---|
| Land speed cap, braking | $600, $80 | $800, $40 |
| Land and underwater jump impulse | $680, $380 | $700, $700 |
| Early release cap underwater | -$200 | -$400 |
| Walking and rolling slope factors | $20/256, $50/256 | $2A/256, $20/128 |

Speed shoes retain their own values. The land settings return when the shoes expire or when leaving water. The jumping changes apply to Sonic's ordinary jump. Special Stage physics are separate.

Enable debug using the instructions below. The following tests use the first controller unless specified.

| Input | Result |
|---|---|
| Hold A and C through a title card with the debug cheat | Spawn with a shield |
| Hold A on a slope | Bypass walking and rolling slope acceleration. A remains a jump button. |
| Up + B while playing | Freeze object updates and show the pose viewer over the current background. Other sprites are hidden. B by itself still enters object editing. |
| D-pad, B, C in the viewer | Move one pixel, cycle the four flips, advance through the 25 animation selections |
| A in the viewer | Toggle frame inspection. Tap C to step or hold it to cycle frames 1 through 82. |
| Start in the viewer | Restore the player's original position and state |
| Controller two Left or Right | Raise or lower Labyrinth water one pixel per tick. Release to resume scripted control. |
| Controller two A | Suspend the timer of an existing invincibility power-up while held |
| Controller two B | Read X and Y velocity, ground speed and angle/status in hexadecimal |
| Controller two C or Up | Compare player position with background scroll, or read level boundaries |
| B to enter object editing in Marble | Show lava tag corner markers. All three widths are in the placement list. |

The pose controls follow SPACT 751-830 and the frame range in PLAYER 2123-2128. The current background replaces PHOTO's unavailable shot setups. Entry and exit controls, the frame toggle and additional controller shortcuts are new. GAME 149 and 401-412, PLAYER 141 and 910-914, and the SCORE section in chapter 28 describe the shield, water, invincibility, slope and HUD tests.

### Things to watch in normal play

* Check horizontal centering, overhead bounces, the $520 wall threshold and the slower Newtron in Green Hill. Terrain contact still uses the earlier restoration's separate half-speed ball response.
* Check the whole-screen Labyrinth ripple, slower water slides, the moving boss thruster and the charred face on defeat. The two boss changes correct dormant branches in BOSS2 385 and 429-432. REV00 lacks the later foreground ripple table and retains its standard background routine.
* Check the faster grass fire and earlier lava wall in Marble, then the narrower fan push area and revised seesaw arc in Star Light.
* In Scrap Brain, watch the faster junction, the sides and undersides of visible vanishing blocks, and Ball Hog shots that last through the eight-second fuse. After the ending logo, press A, B or C for the credits.
* The zone card starts the music on its second update while preserving special track choices for SBZ3 and Final Zone. Test the attract demos and end credits because their input recordings predate these movement changes.

The earlier parameters and behaviors are documented in chapters 13, 14, 16 and 28-31. The Ball Hog burst uses the supplied bakuhacg stream and the four surviving object $24 mappings. Its old $41C tile range conflicts with the Bomb and Orbinaut. Before loading level chunks in SBZ1/2, the loader uses temporary chunk RAM and sends 18, 9, 6 and 3 tiles to $331, $6C0, $2A9 and $3FD. The last frame is split into two pieces in column order. The normal enemy and boss explosion path stays separate.

## First pass playtest

| Where | What to try | Expected result |
|---|---|---|
| Green Hill 1 | Run right to X $01B0. Push or climb onto the boulder. | It rolls after a push or after Sonic moves past it. Watch for rider drift on slopes. |
| Marble 1 | Approach X $01C0. | Splats hops in place, then moves toward Sonic. It is also in the Marble and Star Light debug lists. |
| Anywhere with room | Jump from standing. Start a roll, release Down, tap Down again. | The jump starts upright. A second tap cancels a ground roll with ten pixels of clearance. |
| Near a wall | Hit a wall or flat ceiling after curling in midair. | The velocity into the surface reverses at half strength. Normal floor landings are retained. |
| Labyrinth 1, 2, 3 and Scrap Brain 3 | Look for the goggles monitor at X $0510, $0050, $0450 and $0510 respectively. | It refills air, then prevents the countdown until damage or reset. This effect is experimental. |
| An ordinary signpost with 50+ rings and fewer than six emeralds | Enter the giant ring normally, then try holding Up on a later run. | Normal entry goes to a special stage. Up plays the old disappearance and return. The restored SBZ2 ring always uses the temporary warp to preserve the scripted transition. |
| Act results | Press a jump button during the tally. | Sonic can perform the zone-clear pose at the right edge. |
| End of an act with a capsule | Land normally on its switch, or hold Down as you land. | Normal release is unchanged. Down selects the alternate target. Stay over it and bounce through eight hits. |
| Scrap Brain | Watch Ball Hogs between throws. In Act 2 hold Up as a tube lets go. | Hogs patrol between throws. Tubes can launch Sonic upward. Release Up to use the normal exit on subsequent rides. |

For level select on an overseas console, enter **Up, Down, Left, Right**, then hold A and press Start after the chime. The restored Japanese sequence is **Up, Up, Down, Down, Left, Right, Left, Right**. To try debug mode on an overseas console, press C twice before completing the direction sequence and hold A as the level starts. With debug active, ordinary ringless hits are survivable. Test the two-stage death by falling into a pit outside object-edit mode. After the shrink, A returns to the title and B or C gives two seconds of invulnerability. Reviving over a pit leaves you above the same gap. Steer toward land.

## How much of the placement data survives

All values below are hexadecimal. The local placement comparison in chapter 27 gives seven complete REV01 additions, including the two that shipped in REV00. The high bits of a record carry placement flags.

| Zone | X, Y | Object | Basis |
|---|---|---|---|
| GHZ1 | 01B0, 0398 | 19 rolling boulder | New example location chosen over a flat section |
| GHZ2 | 1A40, 0218 and 1B30, 01E8 | 18 platforms, subtypes 01 and 03 | ZONE1ACT 1330 and 1345 |
| LZ1 | 1098, 0210 | 36 spikes, subtype 40, Y flip | ZONE2ACT 307 |
| LZ3 | 1320, 0410 and 1520, 04E0 | 57 spike ball, subtype 26, and 60 Orbinaut | ZONE2ACT 1445 and 1523. Already in REV00 |
| MZ1 | 01C0, 0250 | 4F Splats | New example location |
| SBZ1 | 22B8, 02E0 | 4B giant ring | ZONE6ACT 935 |
| SBZ2 | 1F40, 0550 | 4B giant ring | ZONE6ACT 1829 to 1849 |
| SBZ2 | X 1EC0 to 1F20, Y 0540 to 0578 | Five 7D bonus points | Count and ranges documented. Exact coordinates and reward subtypes estimated |

The build preserves out-of-order retail entries and skips identical additions already present in edited layouts. To remove the two demonstration locations, turn off CB_ProtoSpawns. To use only the shipped placements, also turn off CB_CutPlacements.

## Findings from the first reconstruction

| Area | Finding and correction |
|---|---|
| Retail baseline | The prior retail mode already passed all three known ROM hashes. The 112 game modules follow Appendix A. The 140 object IDs, 376 active REV01 RAM entries and original placement counts checked out. |
| Names and boundaries | Appendix B had 777 exact global and 33 matching local label addresses. Added eight aliases, restored scdtblwk to the linked collision table, and moved the SPGAME loop label to the store. All 820 addresses and 20 constants now resolve for retail REV01. The demo recorder's swbuffer follows the end of the ROM. The old RAM proposals remain commented out. |
| Source coverage | Restored the omitted actwk02 through actwk3e names, hardware and VRAM aliases, and additional translated annotations for the player animations, ending, collision, spikes and pattern load cues. Four boss EXIT stubs have a different owner in chapter 31 than the file split in Appendix A. Both interpretations are documented in the source. |
| Build compatibility | Two short-range ending transfers failed in restored REV00. The victory jump also depended on an animation only defined with apex curl. Both configurations now assemble. Long-distance death transfers have a shared absolute jump. |
| Debug death | The previous wait loop read the joypad copy updated only during normal play. It now reads fresh input, uses the documented second hop of -$800 and sound $A6, saves the death height across configurations and clears overlapping collision state on revival. |
| Ride and jump | The old boulder passed its new X as its previous X, giving zero movement to riders. It now preserves previous X and separates the rider flag from the floor check. The act-clear jump now receives button input despite forced running and keeps its pose through the apex. |
| Graphics | Marble Splats uses $4E1 through $4FD between existing enemy patterns. The warp uses $462 through $49C in the mutually exclusive ring-flash area, avoiding shield and invincibility art. The signpost waits for slot 7 to return Sonic. |
| ROM layout | The earlier default build grew to 551,288 bytes. Art padding, extra bundled art and sound placement were contributing factors. The default now reuses padding before the art, object table and driver. REV00 with all features and the optional FixBugs configuration can still grow to 551,288 bytes. |

## Evidence and remaining limits

* Chapters 28 to 31 supply the cut branches, timing hints and table values. The previous project's boulder and Splats implementations served as the starting point. Their claimed prototype provenance was not independently checked against a separate prototype ROM.
* The old ball collision draft contains an invalid instruction. This build implements its half-speed reflection for axis-aligned wall and ceiling contacts. Full slope-normal reflection, its earlier landing logic and the discarded animation system remain open.
* The goggles icon, type 8 and plpower_a flag survive. The original effect routine simply returns. The designated monitor locations and full-air behavior are new. The walking Ball Hog uses the documented speed of $40 and existing poses. The patrol length and edge checks are reconstructed. The original walking frames remain unresolved. The second pass restores the separate explosion graphics.
* The optionally triggered launcher, warp control, switch challenge and input gates are integration choices. The eight-hit center uses the documented health, height formula and boss-hit sound, then hands off to each zone's normal release sequence. The boss engine burst uses the documented offset. The new controls let the retail routes remain accessible.
* The extra scrolling plane, development-hardware recorder, animated logo with missing maps, alternate spike-bridge art and the full standalone experiments in chapter 32 remain outside the playable build. The pose viewer uses part of the PHOTO workflow. Reassigning those experiments to retail stages would require new design decisions or assets.

## Validation record

The expanded REV01 ROM is 556,680 bytes. Header checksum **52FD**. SHA-256 **f987406423d7509270a89e9d57b0159433d6032e99c8e4e751a300e8bc72bc8b**. The Sega sample starts at $80000 because the driver cannot stream across a $8000-byte bank boundary. The new grids follow at $86978 and $86E88.

The second pass passed 36 builds covering three stock revisions, three restored revisions, separate FixBugs and AllOptimizations builds, the first pass settings, and each of the 27 new switches turned off individually. Two default assemblies matched byte for byte. The verifier compares all 5,392 cells against the supplied text, checks the six original pointers and confirms the new burst tile destinations avoid the listed graphics cues.

Selected compiled 68000 instructions were exercised in isolation with synthetic RAM and inputs. Checks covered layout selection, padded maps, reset and retry, movement, camera, the pose controls, HUD values, water, burst writes and timing, the Labyrinth boss, junction and credits controls. External calls such as graphics decompression and rendering were simulated where needed. A full emulator or hardware playthrough is still outstanding.

### First pass baseline

The previous REV01 ROM is 524,288 bytes. Header checksum **2FB9**. SHA-256 **8daea5a76c19f6c44781e2d7e46ef0f5e9b2e810cdbd96dbd50ce6bbe6ffe4f8**.

| Stock build | Verified MD5 with CodeBook disabled |
|---|---|
| REV00 | 1bc674be034e43c96b86487ac69d9293 |
| REV01 | 09dadb5071eb35050067a32462e39c5f |
| REVXB | c6c15aea60bda10ae11c6bc375296153 |

I built the three restored revisions and the three stock revisions, plus REV01 with FixBugs and AllOptimizations separately. I checked 48 individual assembly configurations and compared two independent default builds with the project output. The optional verifier checks the header and checksum, key dispatch pointers, active RAM and object names, layouts and path data. It also checks the reference hash in stock mode and Appendix B in stock REV01.

During review I ran selected compiled 68000 instructions with test inputs and simulated calls to supporting routines. These checks covered wall and ceiling response, apex and leap state, clearance, button handling, individual ring timers, capsule hit counts, warp selection and return, tube speeds, aqualung boxes and Splats wake distances. They do not exercise the complete game. Full emulator and hardware playtesting remain outstanding. Prioritize riding the boulder, running the attract demos with the changed physics, underwater transitions, the capsule after each boss and the SBZ2 exit.
