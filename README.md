# Sonic 1 Explore Source: The Sonic Code Book edition

This is the Sonic Retro Sonic 1 disassembly (REV01, Feb 2026, commit 00e847c, the
build The Sonic Code Book was checked against), reworked toward the original 1991
source as the book describes it: https://hiddenpalace.org/The_Sonic_Code_Book.
The book's notes are AI-generated and unverified by its editors; treat them as leads.

## What changed

* **Original names.** 777 routines/tables (AC.EVT, TBL.EQU), 32 mid-routine labels,
  252 RAM variables plus 150 more as equates (EQU.LIB), object fields (`xposi`,
  `cddat`, `r_no0`...), Sonic's fields (`nocolitimer`, `dietimer`...), game modes,
  all 140 object IDs (ACTEQU.LIB `*_act`), status/render bits, VBlank IDs.
  Every renamed label keeps its disassembly name in a `; disasm:` comment.
* **Original file layout.** `sonic.asm` now plays the part of `AL.LNK`: it includes
  the 112 original modules in link order (`MAIN.ASM` ... `DEVTBL.ASM`), then the
  other four ROM images: `DATA.ASM`, `TBL.ASM`, `ACTTBL.ASM`, `HEGBNK.ASM`.
  `Constants.asm`+`Variables.asm` are now `EQU.LIB`, `Macros.asm` is `MACRO.LIB`.
  `_inc`/`_incObj` were merged into the modules (`; ---- begin <old file>` markers
  show where each came from). `_maps`, `_anim` and all data stay put, so SonLVL works.
* **Translated developer comments.** 803 lines from the book's Appendices N and O,
  inline above their label where it exists, otherwise in a block at the top of
  their module, with the original file and line.
* **Cut content restored**, each behind a switch at the top of `sonic.asm`.

## Restoration switches (top of sonic.asm)

| Switch | Default | What it restores |
|---|---|---|
| `CodeBook` | 1 | Master switch. **0 = the exact retail ROM** (REV01, or REV00 with `Revision = 0`). |
| `CB_HeadBump` | on | Walking into a low ceiling stops Sonic (hedcolchk). |
| `CB_ApexCurl` | on | Sonic jumps upright and curls near the top of the jump (rollatackchk); jumping from a roll un-curls him. |
| `CB_VictoryJump` | on | Jumping while the act-clear card is up plays the victory leap. |
| `CB_RandomMonitors` | on | Monitor contents are random (types 1-6, rings most often). |
| `CB_FiftyRingLife` | on | Extra life at 50 rings too. |
| `CB_Splats` | on | Splats (object $4F), from the prototype ROM. Art in SLZ at tile $448; in SLZ's debug list. |
| `CB_DrownSprite` | on | Sonic holding his breath underwater (REV00-only art loaded again). |
| `CB_DebugRevive` | on | With the debug cheat: two-stage death, then A = title, B/C = revive. |
| `CB_RollingBall` | on | GHZ rolling boulder (object $19): solid, pushable, rolls on slopes. In GHZ's debug list. |
| `CB_ProtoRingWarp` | **off** | Prototype giant ring: Sonic vanishes and returns instead of a special stage. |
| `CB_OldTimeBonus` | on | The stingier original time-bonus table. |
| `CB_OldSecretCode` | on | Japanese level-select code: Up, Up, Down, Down, Left, Right, Left, Right. |

Not restored (not enough of it survives, or it only worked on development hardware):
the ball bounce physics, plane z (third scroll layer), the walking Ball Hog (its art
no longer has walk frames), the spike bridge's old art set, the demo recorder (it
writes to $80000, ICE memory past the cartridge), the animated SEGA logo (its maps
were never in the tree), the aqualung (only a stub and art survive).

## Building

Run `build.bat` as before. With `CodeBook = 1` the ROM is no longer the retail game,
so `chkbitperfect.bat` will report a mismatch; set `CodeBook = 0` to check.
The book's chapters are saved in `CodeBook notes/`.

---

s1disasm_git
============

The very latest Sonic 1 Disassembly.

See: http://info.sonicretro.org/Disassemblies

DISCLAIMER:
Any and all content presented in this repository is presented for informational and educational purposes only.
Commercial usage is expressly prohibited. Sonic Retro claims no ownership of any code in these repositories.
You assume any and all responsibility for using this content responsibly. Sonic Retro claims no responsibiliy or warranty.
