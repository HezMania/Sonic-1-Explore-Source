# ENEMY.ASM · October 1990 test objects

Pass 3 also integrates the two enemy routines into the main ROM. This folder retains the isolated test. Its build disables Pass 3 in a temporary copy to reproduce the earlier standalone ROM.

## Try the test

Open **s1enemy.bin** in a Mega Drive or Genesis emulator and start Green Hill Act 1. The moving 5×5 grid of X tiles starts to the right of the player. Stay still for its first jump, then move to the other side before its next takeoff. The three static grids appear farther right near the restored boulder. All four test objects are harmless.

Open **EnemyTrace.html** locally to step through two recorded runs with a stationary target. Choose X = 80 or X = 290 and select **Launch** to see the two horizontal directions. The tick counter begins at 0 on the first object update. This replay covers the object and its floor probes. The ROM is the place to test actual rendering and play.

## Evidence and reconstruction choices

The local CodeBook chapter 32 describes ENEMY.ASM dated 19 October 1990. The original file is absent from this project. The test recreates its two exported enemy objects and supporting routines. The notes list advasp0 and patchg as commented out of the exports. The ordinary title screen and global animation interpreter remain unchanged.

| Evidence in chapter 32 | Implementation |
|---|---|
| Lines 338–354 describe enemy00 and enemychg | Starts falling, senses the floor at ±7 horizontally and +14 vertically, waits 96 ground updates, then jumps toward the player at ±$200 and −$600. Uses the project's speedset and fcol. |
| Five 40×40 frames | E01, E02, E02, E01, E03, E03 for eight updates each. E04 on ascent and E05 on descent. |
| Lines 356–358 describe enemy01 | Static E1, E2 and E3 at 48×48, 48×32 and 8×8. Test subtypes 0, 1 and 2 select each pose. |
| Lines 406–435 describe patchg, dirchk and levermove | Local four-command animation interpreter, facing check, and an unused $400 sine/cosine movement helper. |

All new graphics use the supplied **placeholderX.png** only. The original piece records, tile numbers, reuse pattern and silhouettes are unknown. The test fills the stated rectangles with 8×8 X cells. Green pixels use a different palette index for each hopper frame and black pixels stay black. The lower edge of the moving grid is aligned with its floor sensors. These choices make the state visible without inventing enemy artwork.

The test borrows unused object slots $02 and $03. These are test IDs. The notes associate the same numbers with separate ACT.ASM experiments. The old graphic words $03D0 and $2580 no longer identify enemy graphics. The preview uses $03E8 and $23E8, with one shared 24-tile load between the GHZ rock and Crabmeat. The four records below are new test placements. The existing boulder and original records stay in order.

| Object | X | Y | Subtype |
|---|---|---|---|
| enemy00 | $00F0 | $0378 | 0 |
| enemy01 E1 | $019C | $0370 | 0 |
| enemy01 E2 | $01D4 | $0370 | 1 |
| enemy01 E3 | $01FC | $0370 | 2 |

The test also appends four entries to the Green Hill debug list. The notes specify colicnt = 1 but no corresponding player damage type. The test leaves colino at zero. The floor adapter saves the player's angle buffers, uses floor-facing probes and accepts distances within the REV01 floor routine's ±14 pixel window. The falling object is removed below the level. These integration choices cannot establish the exact October behavior.

## Rebuild and check

From the project root in PowerShell with Python 3.9 or later, run the following commands.

```powershell
python -B EnemyTest/build_enemy.py
python -B EnemyTest/probe.py
```

The builder works in a fresh temporary subfolder of EnemyTest. It copies the build inputs, hooks the two object pointers, adds the test graphics load and records, and assembles with the bundled tools. Only the separate test ROM and its symbols are published here. No change to the main build is required.

The build checks the ROM header and checksum, object pointers, original and test placements, art ranges, animation bytes and sprite rectangles. The probe runs the compiled routines through a small instruction harness with the real GHZ1 level, decompressed chunks and collision data. It tests both directions, static poses, animation commands, shared scratch preservation and the placeholder mask. It writes enemy_trace.csv and EnemyTrace.html. The probe stops at frameoutchk or frameout. It does not test the display queue, graphics processor, sound, console timing or full gameplay.

The tested build is 558,732 bytes. Its Genesis checksum is $1EBF and its SHA-256 is 6995a8b5ba40d266518a7ed0072a82e6f42c93698e45f14ab66eae911d037042.
