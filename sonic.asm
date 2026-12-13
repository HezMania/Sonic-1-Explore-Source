;  =========================================================================
; |           Sonic the Hedgehog Disassembly for Sega Mega Drive            |
;  =========================================================================
;
; Disassembly created by Hivebrain
; thanks to drx, Stealth and Esrael L.G. Neto
; ---------------------------------------------------------------------------
; NOTE:
; Set your editor's tab width to 8 characters wide for viewing this file.

; ===========================================================================
; ASSEMBLY OPTIONS:

Revision = 1
; 	| If 0, build the original version of the game, dubbed REV00
; 	| If 1, build the later version, dubbed REV01, which includes various bugfixes and enhancements
; 	| If 2, build the hacked version from Sonic Mega Collection, dubbed REVXB,
;	|       which (sloppily) fixes the infamous "spike bug" -- not recommended

FixBugs = 0
;	| If 1, enables various bugfixes across the game and sound driver
;	| See also FixMusicAndSFXDataBugs

AllOptimizations = 0
;	| If 1, enables all optimizations
SkipChecksumCheck = 0|AllOptimizations
;	| If 1, disables the slow bootup checksum calculation
ZeroOffsetOptimization = 0|AllOptimizations
;	| If 1, makes a handful of zero-offset instructions smaller
PaddingOptimization = 0|AllOptimizations
;	| If 1, removes about 3 KB of various superfluous padding

EnableSRAM = 0
;	| If 1, enable SRAM support
BackupSRAM = 1
;	| 0 = no saving (read-only SRAM); 1 = allow saving
AddressSRAM = 3
;	| 0 = odd+even; 2 = even only; 3 = odd only
;	| (odd only is the most common)

ZoneCount = 6
;	| Used for the zonewarning macro. Do not change, unless more zones get added.
;	| Discrete zones are: GHZ, LZ, MZ, SLZ, SYZ, and SBZ

; ---------------------------------------------------------------------------
; THE SONIC CODE BOOK RESTORATIONS
; Cut content put back from the original 1991 source notes
; (https://hiddenpalace.org/The_Sonic_Code_Book) and the prototype ROM.
; Every switch is 0 or 1. With CodeBook = 0 the ROM is the retail game again.
; ---------------------------------------------------------------------------
CodeBook = 1
;	| Master switch for everything below.

CB_HeadBump = 1&CodeBook
;	| hedcolchk: walking into a low ceiling stops Sonic dead (PLAYER.ASM:233).
CB_ApexCurl = 1&CodeBook
;	| rollatackchk: Sonic jumps upright and curls into a ball near the top of
;	| the jump; jumping out of a roll un-curls him (PLAYER.ASM:252, :853-861, :1025-1043).
CB_VictoryJump = 1&CodeBook
;	| Jumping while the act-clear card is up plays the victory leap
;	| instead of the ball (PLAYER.ASM:864-877).
CB_RandomMonitors = 1&CodeBook
;	| Monitors roll their contents from the system timer instead of
;	| using their subtype (ITEM.ASM:53-60).
CB_FiftyRingLife = 1&CodeBook
;	| An extra life at 50 rings as well as 100 and 200 (RING.ASM:148-151, ITEM.ASM:274-277).
CB_Splats = 1&CodeBook
;	| Splats (usa, object $4F), ported from the prototype ROM. Its art loads in
;	| Star Light Zone at tile $448, the hole the original PLC leaves for it,
;	| and it is in SLZ's debug list (USA.ASM:16-135, EDIT.ASM:347).
CB_DrownSprite = 1&CodeBook
;	| The drowning-countdown master object shows Sonic holding his breath
;	| (plawapat "S01", art mogakicg) while he is underwater (PLAYSUB.ASM:329-338).
;	| Loads the REV00-only art again (DEVTBL.ASM:210).
CB_DebugRevive = 1&CodeBook
;	| With the debug cheat on, death is the old two-stage version: Sonic hops,
;	| hops again and shrinks away at the height he died at, then waits for a
;	| button. A = title screen, B or C = revive there with 2 s of
;	| invulnerability (PLAYER.ASM:1608-1612, :1654-1668, :2463-2507).
CB_RollingBall = 1&CodeBook
;	| Object $19 (ball) is the GHZ rolling boulder again: a solid ball you can
;	| stand on and push, that rolls on Sonic's own slope code once pushed or
;	| once Sonic is to its right (BALL.ASM version C, :18-219). Ported from
;	| the prototype ROM, which runs that version. Place it from GHZ's debug list.
CB_ProtoRingWarp = 0&CodeBook
;	| OFF by default: it replaces the special stage entry. The prototype's
;	| giant ring: touching it spawns backto (object $4A), which makes Sonic
;	| vanish and come back 2 s later. Not a special stage entry (Chapter 8).
CB_OldTimeBonus = 1&CodeBook
;	| The stingier time-bonus table kept beside the live one
;	| (GOLE.ASM:157-158, GAME.ASM post-end :1429-1465): 5000 only under 15 s.
CB_OldSecretCode = 1&CodeBook
;	| The Japanese level-select code is the older Up, Up, Down, Down,
;	| Left, Right, Left, Right (ADVA.ASM:333).

; ===========================================================================
; AS-specific macros and assembler settings
	cpu 68000
	include "MacroSetup.asm"

; ===========================================================================
; Simplifying macros and functions
	include	"MACRO.LIB"

; ===========================================================================
; Equates section - Names for constants
	include	"EQU.LIB"

; ===========================================================================
; Equates section - Names for variables

; ===========================================================================
; Expressing sprite mappings and DPLCs in a portable and human-readable form
SonicMappingsVer = 1
SonicDplcVer = 1
	include	"_maps/_MapMacros.asm"

; ===========================================================================
; start of ROM

; ===========================================================================
; The program, in the original AL.LNK link order (112 modules),
; followed by the data, table, object-placement and sound images.
; ===========================================================================

		include	"MAIN.ASM"
		include	"INT.ASM"
		include	"IO.ASM"
		include	"COLOR.ASM"
		include	"ETC.ASM"
		include	"LOGO.ASM"
		include	"ADVA.ASM"
		include	"GAME.ASM"
		include	"SPGAME.ASM"
		include	"CONT.ASM"
		include	"ENDING.ASM"
		include	"ENDDEMO.ASM"
		include	"SCROLL.ASM"
		include	"SCRCHK.ASM"
		include	"HASHI.ASM"
		include	"BURANKO.ASM"
		include	"THASHI.ASM"
		include	"SHIMA.ASM"
		include	"BALL.ASM"
		include	"BREAK.ASM"
		include	"BGSPR.ASM"
		include	"SWITCH.ASM"
		include	"DOOR.ASM"
		include	"BUTA.ASM"
		include	"FRIEND.ASM"
		include	"KANI.ASM"
		include	"HACHI.ASM"
		include	"RING.ASM"
		include	"ITEM.ASM"
		include	"ADVASP.ASM"
		include	"FISH.ASM"
		include	"MOGURA.ASM"
		include	"YUKA.ASM"
		include	"OCHI.ASM"
		include	"TURI.ASM"
		include	"SWITCH2.ASM"
		include	"BOX.ASM"
		include	"ZONE.ASM"
		include	"TOGE.ASM"
		include	"JYAMA.ASM"
		include	"BRKABE.ASM"
		include	"ACTION.ASM"
		include	"ACTSET.ASM"
		include	"SJUMP.ASM"
		include	"KAMERE.ASM"
		include	"ARUMA.ASM"
		include	"KAGEB.ASM"
		include	"FIRE.ASM"
		include	"FBLOCK.ASM"
		include	"SIGNAL.ASM"
		include	"BOBIN.ASM"
		include	"GOLE.ASM"
		include	"YOGAN.ASM"
		include	"MUSI.ASM"
		include	"USA.ASM"
		include	"YADO.ASM"
		include	"RIDECHK.ASM"
		include	"BRYUKA.ASM"
		include	"DAI.ASM"
		include	"BAT.ASM"
		include	"DAI2.ASM"
		include	"TEKYU.ASM"
		include	"FETAMA.ASM"
		include	"ELEV.ASM"
		include	"PEDAL.ASM"
		include	"STEP.ASM"
		include	"ETCSPR.ASM"
		include	"FUN.ASM"
		include	"SISOO.ASM"
		include	"BROBO.ASM"
		include	"UNI.ASM"
		include	"YARI.ASM"
		include	"DAI3.ASM"
		include	"KAZARI.ASM"
		include	"KASSYA.ASM"
		include	"AWA.ASM"
		include	"MIZU.ASM"
		include	"PLAYER.ASM"
		include	"PLAYSUB.ASM"
		include	"FCOL.ASM"
		include	"DIRCOL.ASM"
		include	"MAWARU.ASM"
		include	"HAGURUMA.ASM"
		include	"BELT.ASM"
		include	"PATA.ASM"
		include	"NOKO.ASM"
		include	"DAI4.ASM"
		include	"YUKAE.ASM"
		include	"ELE.ASM"
		include	"BELTC.ASM"
		include	"YUKAI.ASM"
		include	"SHOOTER.ASM"
		include	"IMO.ASM"
		include	"SAVE.ASM"
		include	"BTEN.ASM"
		include	"STAFF.ASM"
		include	"BOSS1.ASM"
		include	"BOSS2.ASM"
		include	"BOSS3.ASM"
		include	"BOSS4.ASM"
		include	"BOSS5.ASM"
		include	"BOSS6.ASM"
		include	"BOSS7.ASM"
		include	"B7ETC.ASM"
		include	"MASIN.ASM"
		include	"COLI.ASM"
		include	"SPRSCR.ASM"
		include	"SPACT.ASM"
		include	"EFECT.ASM"
		include	"SCORE.ASM"
		include	"EDIT.ASM"
		include	"DEVTBL.ASM"
		include	"DATA.ASM"
		include	"TBL.ASM"
		include	"ACTTBL.ASM"
		include	"HEGBNK.ASM"
