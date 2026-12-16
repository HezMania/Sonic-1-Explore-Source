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
; (https://hiddenpalace.org/The_Sonic_Code_Book) and the supplied reconstruction.
; See RESTORATION.md for evidence, experimental choices and playtest notes.
; The master switch at 0 restores the retail code and data.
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
;	| Splats ($4F) in Star Light and Marble, including debug placement.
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
CB_ProtoRingWarp = 2*CodeBook
;	| 0 = retail, 1 = always vanish for 2 seconds, 2 = hold Up for vanish.
;	| The restored SBZ2 ring always uses the temporary warp.
CB_OldTimeBonus = 1&CodeBook
;	| The stingier time-bonus table kept beside the live one
;	| (GOLE.ASM:157-158, GAME.ASM post-end :1429-1465): 5000 only under 15 s.
CB_OldSecretCode = 1&CodeBook
;	| The Japanese level-select code is the older Up, Up, Down, Down,
;	| Left, Right, Left, Right (ADVA.ASM:333).

CB_RollCancel = 1&CodeBook
;	| Tap Down again during a ground roll to stand up if there is headroom.
CB_BallBounce = 1&CodeBook
;	| Reflect half the impact speed when a curled jump hits a wall or ceiling.
CB_LostRings = 1&CodeBook
;	| Up to 48 rings with individual spin and expiry.
CB_Afterburner = 1&CodeBook
;	| Engine ignition puff during the five zone boss escapes.
CB_Capsule = 1&CodeBook
;	| Hold Down when landing on the capsule button for the eight-hit variant.
CB_CutPlacements = 1&CodeBook
;	| Earlier object layout records from the Code Book comparison.
CB_ProtoSpawns = 1&CodeBook
;	| New demonstration placements for the GHZ boulder and MZ Splats.
CB_Aqualung = 1&CodeBook
;	| Experimental effect for the surviving MIZU monitor and plpower_a.
CB_TubeLaunch = 1&CodeBook
;	| Hold Up as an SBZ teleporter releases Sonic to try the old launcher.
CB_WalkingHog = 1&CodeBook
;	| SBZ Ball Hogs patrol between volleys. Reuses the shipped poses.
CB_OldFuse = 1&CodeBook
;	| Earlier fixed eight-second Ball Hog cannonball fuse.

; Second pass. See RESTORATION.md for sources and new control choices.
CB_HogBurst = 1&CodeBook
;	| Restore the $24 cannonball burst with its original 36 tiles in Scrap Brain.
CB_FanRange = 1&CodeBook
;	| Earlier, narrower Star Light fan push area.
CB_WallSpeed = 1&CodeBook
;	| Rolling speed threshold of $520 for breaking smashable walls.
CB_TestStages = 1&CodeBook
;	| B or C on SPECIAL STAGE in level select loads a cut map with A/B rotation.
CB_StageJump = 1&CodeBook
;	| Restore the special-stage variable-height jump and reversal start speed.
CB_StageRetry = 1&CodeBook
;	| Hold Up on a regular Special Stage GOAL to restart that stage.
CB_SolidBounce = 1&CodeBook
;	| Bounce downward after hitting the underside of a solid object.
CB_FastJunction = 1&CodeBook
;	| SBZ rotating junction advances every two frames.
CB_BlockPlatforms = 1&CodeBook
;	| SBZ vanishing platforms are full solid blocks when visible.
CB_SlideSpeeds = 1&CodeBook
;	| Use the earlier seven-entry Labyrinth slide table.
CB_Seesaw = 1&CodeBook
;	| Star Light seesaw ball uses the earlier two-step launch speeds.
CB_Newtron = 1&CodeBook
;	| Newtron glide speed of $180.
CB_GrassFire = 1&CodeBook
;	| Burning grass spreads four pixels per tick.
CB_LavaWall = 1&CodeBook
;	| Trigger the Marble lava wall at $E0 horizontal range.
CB_LavaMarkers = 1&CodeBook
;	| Draw four markers around Marble lava tags in debug mode.
CB_WaterTest = 1&CodeBook
;	| In debug mode, controller 2 moves the water with Left and Right.
CB_FullRipple = 1&CodeBook
;	| Apply the early 128-line ripple over the full REV01 Labyrinth screen.
CB_CenterCamera = 1&CodeBook
;	| Use the old horizontal center target, retaining boundary/speed limits.
CB_CardMusic = 1&CodeBook
;	| Let the title card trigger zone music after its one-tick delay.
CB_EndWait = 1&CodeBook
;	| Wait for A, B or C after the ending logo before credits.
CB_LabyrinthBoss = 1&CodeBook
;	| Reconnect the moving flame and read the ship damage flag for the face.
CB_Pose = 1&CodeBook
;	| In debug mode, Up+B enters the play02 pose and frame viewer.

CB_EarlyMotion = 1&CodeBook
;	| Hold B through a level title card to try the earlier movement values.
CB_StartShield = 1&CodeBook
;	| Hold A+C through a debug-enabled title card to spawn with a shield.
CB_SlopeTest = 1&CodeBook
;	| In debug mode, hold A to bypass slope acceleration.
CB_InvincibilityTest = 1&CodeBook
;	| In debug mode, hold controller 2 A to suspend an active star timer.
CB_DebugHUD = 1&CodeBook

; Restoration Pass 3. Clear Pass3 for the complete previous configuration.
Pass3 = 1&CodeBook
CB_SelectDebug = 1&Pass3
CB_EnemyTest = 1&Pass3
CB_SpikeBridge = 1&Pass3
CB_Diagonal = 1&Pass3
CB_SwitchDoor = 1&Pass3
CB_FHole = 1&Pass3
CB_ACTTests = 1&Pass3
CB_Scenery = 1&Pass3
CB_MarbleTests = 1&Pass3
CB_NormalBounce = 1&Pass3&CB_BallBounce
CB_HogCycle = 1&Pass3&CB_WalkingHog
CB_EarlyTitle = 1&Pass3
CB_PhotoStep = 1&Pass3&CB_Pose
CB_PhotoStages = 1&Pass3&CB_Pose
CB_OldAnimations = 1&Pass3&CB_EarlyMotion

; Pass 4. Keep the earlier 65-switch configuration with Pass4 = 0.
Pass4 = 1&Pass3
CB_TestZone = 1&Pass4
CB_StageRecorder = 1&Pass4&CB_TestZone
CB_PlasmaTable = 1&Pass4
CB_LampTouch = 1&Pass4
CB_SaveRings = 1&Pass4
CB_SBZBarriers = 1&Pass4
CB_SineCater = 1&Pass4
CB_LiveBat = 1&Pass4
CB_SineBubbles = 1&Pass4
CB_EarlyBurro = 1&Pass4
CB_SolidOrbit = 1&Pass4
CB_TouchSpikes = 1&Pass4
CB_RatchetBrick = 1&Pass4
CB_ReverseWalls = 1&Pass4
;	| Debug controller 2 B, C or Up shows speeds, BG scroll or boundaries.
CB_JunctionCenter = 1&Pass4
;	| Restore the separate 48x48 junction center and SBZ debug entry.
CB_SceneryArt = 1&Pass4&CB_Scenery

; Pass 5. Disable the group to reproduce the 81-option scenery build.
Pass5 = 1&Pass4
CB_TestTerrain = 1&Pass5&CB_TestZone&CB_SceneryArt
CB_LogArt = 1&Pass5&CB_SpikeBridge
CB_GatePieces = 1&Pass5&CB_SwitchDoor
CB_HolePieces = 1&Pass5&CB_FHole
CB_Goggles = 1&Pass5&CB_Aqualung
CB_FlashButtons = 1&Pass5
CB_ShortStars = 1&Pass5
;	| Green Hill reconstruction of the ACT scenery frames.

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
	if CB_RollingBall=0
		include	"BALL.ASM"
	endif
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
