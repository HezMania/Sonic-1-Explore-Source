# Sonic 1 Explore Source

The default build is a **569,080-byte REV01 Restoration Pass 5**. Run **build.bat** in this folder and open **s1built.bin** in a Genesis / Mega Drive emulator. The preserved Pass 3 ROM is **s1built.restore65.bin**. The normal build script also rotates **s1built.prev.bin**.

[Pass 5 playtest guide](PASS5.md) covers the spike bridge, gate, FHOLE, goggles, buttons, short star trail and editable terrain. Open [TestStageTiles.html](MappingAudit/TestStageTiles.html) locally to inspect all 243 slots. **s1built.restore81.bin** preserves the final Pass 4 build.

[Pass 4 playtest guide](PASS4.md) covers TEST STAGE, the input recorder and the new gameplay settings. [Pass 3 guide](PASS3.md) covers the earlier Green Hill route and PHOTO. On Level Select, **hold A while selecting a level** to enable debug without entering the extra cheat. Release A once the menu accepts the stage. **B** toggles object placement. To play without debug, release A before selecting with Start. The previous 50-switch ROM is saved in **s1built.restore50.bin**.

[Restoration review and playtest guide](RESTORATION.md) covers the evidence, controls, placement coordinates, fixes and remaining gaps. The source is based on the Sonic Retro Sonic 1 disassembly, identified in the supplied project as commit 00e847c, and the supplied [Sonic Code Book](https://hiddenpalace.org/The_Sonic_Code_Book) notes. Those notes include unverified interpretations. The ROM combines features from different points in development.

## Try the additions

* On **TEST STAGE**, press **C** to start east beside **YASHI**, **KUMO1** and **IWA**. Press **A + C** together for the same start with debug. The palm also appears in the normal Green Hill debug list. See the [scenery guide](PASS4.md#act-scenery) for tile sources and coordinates. **s1built.restore80.bin** preserves the previous junction build.
* Choose **Scrap Brain Act 1** for the rebuilt junction center. The first wheel is at X $0590, Y $0470. To preview just the center, enable debug, press **B**, then tap **A + C** together from the ring. Release both buttons and tap **C** to place a full junction. **s1built.restore79.bin** preserves Pass 4 before the junction change.
* Select **TEST STAGE** just below SPECIAL STAGE. Use **A** for debug, **Start** for normal play or **C** for the east start. The test automatically records. Hold a direction and tap Start to replay (Left), record again (Right), switch starts (Up) or return to the title (Down).
* On the overseas title screen enter **Up, Down, Left, Right**. After the chime hold **A** and press **Start**. On **SPECIAL STAGE** press **B** for the early 36 by 36 layout or **C** for the 64 by 64 test field. **Start** and **A** keep normal stage selection.
* On either test map, **A** and **B** adjust rotation, **Start** stops it, **C** jumps and **Up** resets the map. Press **Down + Start** to leave. These maps contain walls and empty cells. They award no emeralds.
* Hold **B** during a normal level title card to try the earlier run, brake, slope and jump values for that load. Release B before the next title card to return to the usual settings.
* With debug enabled, press **Up + B** during play for the pose viewer. **Start** returns to the original player. The [playtest guide](RESTORATION.md) lists the remaining controls.

## Build options

Edit the switches near the top of **sonic.asm** and run **build.bat**. For a retail comparison set **CodeBook = 0**, keep the other stock options and run **chkbitperfect.bat**. Revision 0, 1 and 2 select REV00, REV01 and REVXB. To return to the restoration, set **Revision = 1** and **CodeBook = 1**, then rebuild.

All 88 feature switches are enabled by default. Some need the input listed below. To disable an individual option change its leading number to 0, preserving the expression that follows it.

| Switch | Default behavior |
|---|---|
| CB_LogArt | Use the original 44 log tiles and a local 12-update timer in Green Hill. |
| CB_GatePieces | Use the two prototype edge door mappings with X tiles. |
| CB_HolePieces | Use both prototype FHOLE mappings with X tiles. |
| CB_Goggles | Draw the nine surviving lens orientations on visible faces in Labyrinth and Test Stage. |
| CB_FlashButtons | Use the original button flash in Spring Yard, Scrap Brain and Test Stage. |
| CB_ShortStars | Run the earlier short invincibility trail. |
| CB_TestTerrain | Enable the separate terrain and graphics bank and three test placements. |
| CB_HeadBump | Stop when walking into a low ceiling. |
| CB_ApexCurl | Jump upright, curl late on ascent, uncurl on a jump out of a roll. |
| CB_VictoryJump | Jump with the zone-clear pose while the results card is up. |
| CB_RollCancel | Tap Down again during a ground roll to stand if there is room. |
| CB_BallBounce | Reflect half of a curled jump's wall or ceiling impact speed. |
| CB_RandomMonitors | System timer selects types 1 through 6, with rings three times as likely as each other type. Aqualung boxes have priority. |
| CB_Aqualung | Experimental goggles effect. Full air until damage or level reset. |
| CB_FiftyRingLife | Award a life at 50 rings as well as 100 and 200. |
| CB_LostRings | Spill up to 48 rings with independent spin and lifetime. |
| CB_Splats | Load Splats in Marble and Star Light and include both debug entries. |
| CB_RollingBall | Enable the pushable Green Hill boulder and debug entry. |
| CB_ProtoSpawns | Place the boulder and Splats near the starts of GHZ1 and MZ1 when their switches are enabled. |
| CB_CutPlacements | Add the older GHZ2, LZ1, LZ3, SBZ1 and SBZ2 records. The SBZ2 group requires the warp. |
| CB_DrownSprite | Display the unused breath-holding sprite as air drops. |
| CB_DebugRevive | With debug enabled, wait after the second death hop. A returns to the title, B or C revives. |
| CB_ProtoRingWarp | Mode 2 uses Up for temporary disappearance. Mode 1 always uses it. Mode 0 keeps retail entry. |
| CB_Afterburner | Spawn a burst at the engine as each of the first five bosses escapes. |
| CB_Capsule | Hold Down on the capsule switch to try the eight-hit target. |
| CB_TubeLaunch | Hold Up at tube release in Scrap Brain for upward launch. |
| CB_WalkingHog | Give Ball Hogs a short patrol between attacks. |
| CB_OldFuse | Use the earlier eight-second Ball Hog cannonball fuse. |
| CB_OldTimeBonus | Use the earlier time-bonus table. |
| CB_OldSecretCode | Use the earlier Japanese level-select sequence. |

### Second pass

The first 23 switches above stay active. For the previous build, leave those values alone and set the following 27 switches to zero.

| Switch | Behavior |
|---|---|
| CB_HogBurst | Ball Hog cannonballs finish with the four-frame object $24 burst in SBZ1 and SBZ2. |
| CB_FanRange | Narrower Star Light fan range. |
| CB_WallSpeed | Smashable wall threshold of $520. |
| CB_TestStages | Both early Special Stage layouts with manual rotation. |
| CB_StageJump | Variable-height Special Stage jumps and immediate reversal at speed $80. |
| CB_StageRetry | Hold Up when touching a regular GOAL block to retry. |
| CB_SolidBounce | Reverse upward speed on solid object undersides. |
| CB_FastJunction | Two ticks per rotation frame for the Scrap Brain junction. |
| CB_BlockPlatforms | Vanishing platforms are full solid blocks while visible. |
| CB_SlideSpeeds | Earlier seven Labyrinth slide speeds. |
| CB_Seesaw | Earlier Star Light seesaw ball launch speeds. |
| CB_Newtron | Newtron glides at $180. |
| CB_GrassFire | Burning grass spreads four pixels per tick. |
| CB_LavaWall | Marble lava wall triggers within $E0 horizontally. |
| CB_LavaMarkers | Show all three lava tag sizes in object edit mode. |
| CB_WaterTest | Debug water adjustment on controller two. |
| CB_FullRipple | Repeat the Labyrinth distortion over the whole screen in REV01 and REVXB. |
| CB_CenterCamera | Horizontal camera target at 160 pixels. |
| CB_CardMusic | Title card starts the music on its second update. |
| CB_EndWait | After the ending logo, press A, B or C to begin the credits. |
| CB_LabyrinthBoss | Moving flame and charred face tied to Eggman's ship. |
| CB_Pose | Object $10 pose controls and the 82-frame viewer. |
| CB_EarlyMotion | Optional early jump, acceleration on slopes, speed and braking values. |
| CB_StartShield | Start with a shield using A and C with the debug cheat enabled. |
| CB_SlopeTest | Hold A in debug mode to bypass slope acceleration. |
| CB_InvincibilityTest | Hold controller two A in debug mode to suspend the star timer. |
| CB_DebugHUD | Controller two can show speeds, background scroll and level limits. |
| CB_SelectDebug | Accept A on the selected level, independent of the old cheat. |
| CB_EnemyTest | Load the October 1990 test enemies and their X placeholders in Green Hill. |
| CB_SpikeBridge | Ride the Green Hill spike logs. |
| CB_Diagonal | Use moving platform subtypes $0D and $0E. |
| CB_SwitchDoor | Press the two-pixel switch to raise a gate. |
| CB_FHole | Place the recessed ground and display-only overlay. |
| CB_ACTTests | Inspect priority, column animation and indexed placeholder tests. |
| CB_Scenery | Place a scrolling cloud and four stationary scenery objects. |
| CB_SceneryArt | Use the resident Green Hill palm and the supplied cloud and rock on the Test Stage. |
| CB_MarbleTests | Place the two cut platform sizes and a flame in Marble. |
| CB_NormalBounce | Project ball impacts onto the surface normal. The B profile adds floor rebounds. |
| CB_HogCycle | Use a frame-2 shot and a 256-update walking phase. |
| CB_EarlyTitle | Draw during the initial wait and rise twelve steps. |
| CB_PhotoStep | Pause and single-step poses or reverse the frame viewer. |
| CB_PhotoStages | Use Down + B for the six-zone PHOTO studio in debug. |
| CB_OldAnimations | Hold B through the title card to try the earlier animation banks. |
| CB_TestZone | Enable the TEST STAGE menu row, separate object list and RAM-built foreground. |
| CB_StageRecorder | Record and replay up to 512 controller runs in TEST STAGE. |
| CB_PlasmaTable | Cycle four reconstructed plasma patterns in Final Zone. |
| CB_LampTouch | Enable the plasma launcher's earlier contact damage. |
| CB_SaveRings | Preserve ring count and life award flags on checkpoint reload. |
| CB_SBZBarriers | Interpret the ten marked SBZ2 monitor records as invisible walls. |
| CB_SineCater | Apply a non-accumulating sine wave to Caterkiller segments. |
| CB_LiveBat | Track live player height and sound the initial swoop. |
| CB_SineBubbles | Drive Labyrinth bubble drift with the sine routine. |
| CB_EarlyBurro | Add the falling Burrobot to the Labyrinth debug list. |
| CB_SolidOrbit | Enable solid sides and undersides on circling Star Light platforms. |
| CB_TouchSpikes | Add contact-only spikes to the Green Hill debug list. |
| CB_RatchetBrick | Add the stepped Marble brick to the debug list. |
| CB_ReverseWalls | Alternate Special Stage wall traversal direction. |
| CB_JunctionCenter | Restore the separate 48x48 center in Scrap Brain and add the junction to its debug list. |

## Source and checks

The 112 game modules follow the link map in **CodeBook notes**. The four data images are DATA.ASM, TBL.ASM, ACTTBL.ASM and HEGBNK.ASM. The original disassembly names remain in comments. The expanded build places the Sega PCM sample at the next bank boundary and the two test layouts after it. The retail build retains the original link boundaries.

The Windows build uses the bundled Lua interpreter. It generates optional object lists through **build_tools/lua/codebook.lua**. Edit the original SonLVL files, since each build replaces the generated CB_ files. SonLVL shows the base placements. The new entries are merged at build time.

After a successful build, **python -B verify_restoration.py** runs optional read-only checks on the ROM, assembler listing and supplied notes. Python 3.9 or later is needed only for this extra check. The check treats the supplied retail layouts and named additions as the reference.

---

s1disasm_git
============

The very latest Sonic 1 Disassembly.

See: http://info.sonicretro.org/Disassemblies

DISCLAIMER:
Any and all content presented in this repository is presented for informational and educational purposes only.
Commercial usage is expressly prohibited. Sonic Retro claims no ownership of any code in these repositories.
You assume any and all responsibility for using this content responsibly. Sonic Retro claims no responsibiliy or warranty.
