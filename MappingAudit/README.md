# Sprite mappings and tile reuse

Open [TestStageTiles.html](TestStageTiles.html) for the Pass 5 Test Stage bank, original spike log, buttons and recovered mapping previews. Run **python -B MappingAudit/test_tiles.py** after publishing a new build to refresh that snapshot.

Open **TileExplorer.html** in a browser. Each distinct tile number has a consistent X color. Click a tile to isolate all its copies, including ones under other pieces. Click the same spot again to cycle through overlapping tiles. **Test current art** draws the specified bank with the selected mapping. **All 133 tables** shows the raw offsets of every decoded sprite entry, including active frames.

The files in this folder are independent of the ROM build. The 802 frame entries include shared pointers and empty frames. This count describes the inventory, not the number of missing graphics.

## Quick reference

| File | Contents |
|---|---|
| TileReuse.png | Labeled findings with hexadecimal tile IDs |
| ColorOnly.png | X patterns at 4× with the column cap and shaft separated |
| NativeTiles.png | X patterns at 1× with transparent gutters |
| ArtComparison.png | Current Green Hill graphics at old and corrected offsets, plus the six surviving fire frames |
| placements.csv | One row per placement in the featured views, including covered tiles |
| inventory.csv | Frame addresses, sizes and repeated relative IDs in the active build |

### Native sheet coordinates

The origin is the upper left. Each X occupies exactly 8×8 pixels. Colors track numeric tile IDs. Check the art bank before inferring reuse across frames.

| Mapping | Top left in pixels | Size in pixels |
|---|---|---|
| YUKA_A | 0, 0 | 64×144 |
| UKISHIMA | 80, 0 | 48×32 |
| SWICH as stored | 144, 0 | 32×48 |
| Optional button flash | 192, 0 | 32×16 |
| F1 through F4, inferred | 80, 64 then 32 pixels apart | 16×32 each |
| SWICH with the proposed −9 adjustment | 192, 96 | 32×48 |

## What the evidence supports

* **ACT scenery.** KUMO1 and IWA use the supplied cloud and rock in the Test Stage. YASHI uses the existing Green Hill bank. Choose an object and click **Test current art** to compare its pieces with the colored X view. The inventory measures sprite bounds. The viewer also includes empty canvas margins, giving KUMO1 its full 88×48 size and YASHI its full 80×80 size.
* **MAWARU / Junction center.** Select this finding for frame $11 ($016613). The four quadrants share tiles $00 through $08. Click one colored X to highlight all four uses. **Test current art** loads the existing SBZ junction bank and Act 1 palette. The 48x48 frame size and four pieces are documented in Appendix K. The flips and offsets follow all sixteen moving frames.
* **Fire (chapter 30, YUKA).** The notes identify four 16×32 frames at $2C–$4B. The local firepat table contains six frames covering $00–$2B. The firecg stream has exactly 44 tiles and the REV00 spare fireball file contains just three. The diagrams assume eight consecutive tiles per cut frame in column order. The original origins, flags and exact piece records are unavailable.
* **Platforms (SHIMA.ASM).** The unused mapping table is at $008AE8 in the scenery build. Its small platform requires 24 consecutive tiles. The current platform uses 16 distinct IDs and repeats its center. All ten pieces of the old column match the active column after a −5 shift. The first two rows of shaft overlap the cap. Use the piece selector to see covered positions.
* **Switch (SWITCH.ASM).** The original frame at $0092C0 in the scenery build uses $54–$5F twice without flipping. In the older numbering this span sits between the small platform and the ledge. The corresponding current gap is $4B–$56. These tiles form a continuous grass and soil pattern, and 10 of 12 appear in GHZ.eni. Block $13 even matches the tile order of a 16×16 section. The −9 shift is a hypothesis. No active placement confirms the intended graphics.
* **Ledge (chapter 30, BREAK).** Applying the documented +9 to current ledge IDs reaches $CD in the right variants. The notes stop at $C9. The viewer preserves the discrepancy rather than changing the final four IDs.
* **Optional flash (SWITCH2.ASM, DEVTBL.ASM).** The frame requires subtype bit 5. The engine adds the object base to the entire sprite attribute word. This produces effective IDs $50F–$512, including a horizontally flipped half. The LZ cork overwrites $50F. MZ omits the four flash tiles. SYZ and SBZ supply them.
* **Other cut records.** The notes give sizes for YUKA4 and YUKA5 without enough piece data to determine reuse. The missing PHOTO graphics also lack complete mappings here. The earlier spike bridge and the Ball Hog blast have corresponding art in this project.

## Regeneration

Use the restored REV01 build, its matching sonic.lst and the supplied placeholderX.png. From the project root, run these commands in PowerShell 7 with Python 3.9 or later.

```powershell
python -B MappingAudit/audit.py
& .\MappingAudit\sheets.ps1
```

The decoder reads the local mapping tables and ROM. It expands pattern IDs down each column before applying flips. A sprite table by itself cannot establish which graphics are in VRAM at a specific moment. Whole-object flips, animation-driven graphics transfers and runtime overwrites require object-specific analysis.
