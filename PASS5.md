# Restoration Pass 5

Open **s1built.bin** in a Genesis or Mega Drive emulator. On the overseas title screen, enter **Up, Down, Left, Right**, then hold **A** and press **Start** after the chime. Select **TEST STAGE** with **A** for debug or **Start** for ordinary play. Both start at the west end. The east start is **C**, or **A + C** with debug. Hold **Up** and tap **Start** to switch ends. Hold **Down** and tap **Start** to leave.

## West to east

All X positions are hexadecimal. The demonstrations combine features from different development dates.

| X | What to test |
|---|---|
| $0660 | Stand on the original Green Hill switch. Step away to pause the gate and return to finish opening it. |
| $06C0 | The prototype gate rises 32 pixels. The non-solid decorative frame is available in debug. |
| $0700 | The floor button alternates every eight updates. Both pressed frames look the same. This independent channel 15 button demonstrates the blink. The earlier switch controls the gate. |
| $0740 | Break the goggles monitor and walk, look up, jump, roll or change direction. The lenses hide when the face is tucked away. |
| $0780 | Break the invincibility monitor and run to see the shorter trail. Both monitors have fixed contents in Test Stage. |
| $0A40 | Ride the eight-segment spike bridge. Each segment advances every 12 object updates. Frame 0 is harmful. |
| $0BC0 and $0C20 | Land inside the 64 by 32 and 64 by 48 FHOLE frames. Their surface is 20 pixels below the origin. |

**B** enters object editing, **A** advances the selection and **C** places it. In the Green Hill list look for the bridge, switch, two door entries and three FHOLE entries together. The first pit entry is a foreground overlay. The last demonstrates ANA_B, which the prototype never selects automatically.

## In the ordinary zones

* Green Hill 1 has the gate at $0128, FHOLE at $03A0 and a bridge at $0410. Green Hill 3 also has four long bridges. The SonLVL object $17 preview shows the new default frames.
* In Labyrinth 1, 2 and 3 and Scrap Brain 3, the existing goggles monitors are at $0510, $0050, $0450 and $0510 respectively. The earlier air effect lasts until damage or reset. A separate face sprite uses the existing Sonic palette and the same whole-object flips. It drops out when the sprite list is nearly full.
* Spring Yard and Scrap Brain 1 and 2 use the original flashing switch routine. Try Spring Yard 1 at $0C00 or Scrap Brain 1 at $0530. Marble lacks the extra four tiles. Labyrinth overwrites the first one with cork graphics. Both keep their normal buttons.
* All regular invincibility pickups run the shorter trail from PLAYSUB. Its four samples are spaced four updates apart instead of six.

## Test Stage graphics

Open [TestStageTiles.html](MappingAudit/TestStageTiles.html) locally. Pick any tile for its VRAM address, palette and source. The slider steps through the eight reconstructed bridge phases. The page is a snapshot of the compiled load destinations, with no network dependencies.

| Pattern IDs | Count | Purpose |
|---|---:|---|
| $24B through $26E | 36 | Nine original goggle orientations |
| $26F through $27A | 12 | Flashing switch, ordinary switch and pressed switch |
| $27B through $289 | 15 | Gate X placeholders for original IDs $EA through $F8 |
| $28A through $2B2 | 41 | Pit X placeholders for original IDs $89 through $B1 |
| $2B3 through $2BA | 8 | Two 16 by 16 terrain blocks |
| $2BB through $33D | 131 | Free for additional patterns in the default build |

The original scenery ends at $24A. These 243 slots are available only in Test Stage. Ordinary Green Hill loads its complete second terrain bank. The bridge uses four other ranges shared across the Green Hill stages, $33E through $349, $398 through $3A7, $6C0 through $6C9 and $7AA through $7AF. The 16-tile span at $398 replaces the shipped pole load. Labyrinth uses $1C6 through $1DD, $2FA through $2FD and $6C0 through $6C7 for its lenses.

### Editing the terrain

1. Open **artunc/Test Stage Terrain.bin** as 4bpp Genesis tiles, two tiles across. The first 128 bytes form grass and the next 128 form soil. These are copies of existing GHZ blocks $13 and $01 with the flips baked in. Each block stores the upper left, upper right, lower left and lower right tiles in that order. Palette line 2 is the third line.
2. To replace the floor artwork, edit the first eight tiles. To expand, append whole 32-byte tiles. The bank starts at $2B3 and holds up to 139 tiles or 4,448 bytes. The assembly checks both boundaries and alignment.
3. Additional tiles need a block reference to appear. Edit **CBGroundBlocks** in **PASS5.ASM**. For example, use the next four tiles for soil by setting d0 to $42BB immediately before the soil loop. Block $01 owns the surface and $0A owns the trim. Leave collision and the background alone when only changing tile references.
4. Run **python -B pass3_build.py --publish**, then **python -B MappingAudit/test_tiles.py**. Reopen the local page to see the new assignments.

## Evidence and checks

The two mapping includes preserve the prototype disassembly's GHZ Edge Door and 1B piece records. The last $AA piece spans another eight tiles, so the final pixel data runs through $B1. The earlier artwork has no reliable match at those tile numbers in the current terrain. The build uses the supplied X mask with cycling colors. Ordinary Green Hill shares one 24-tile placeholder bank across the pit poses. The Test Stage reserves a distinct slot per source tile.

The surviving GHZ log file matches the prototype byte for byte. Its eight inferred frame starts are $00, $06, $0C, $10, $16, $1C, $22 and $26. Their filled log rows align at Y -6 through +5. The original piece table is missing. The 12-update timer follows CodeBook chapter 30. The nine lenses are from the supplied REV00 goggles file. The offsets and choice of lens for each face pose are reconstructed. Chapters 13 and 37 cover the aqualung, flashing switch and old trail.

The default REV01 ROM is 569,080 bytes with checksum **$CCFF**. SHA-256 **f3e7ecbc2bff079088ed9549d23c4258492d6ab35fe9d2ff98d932d53b91c914**. The previous ROM is **s1built.restore81.bin**. Set **Pass5 = 0&Pass4** in **sonic.asm** to reproduce it.

Run **python -B pass5_probe.py** to check the current ROM and listing. The staged build also runs the earlier checks. The probes execute selected assembled instructions with simulated memory and substitute the Nemesis decoder and selected engine calls. They check graphics destinations, mapping bytes, edit cursors, frame flips, monitor selection, switch state and trail timing. Full-speed console or emulator testing is still needed for visual placement, collision feel and sprite limits.
