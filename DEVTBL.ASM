; ===========================================================================
; DEVTBL.ASM
; Original file date 1991-05-14, ROM range 01DD16-01E271 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _inc/LevelHeaders.asm
; ---------------------------------------------------------------------------
; Level Headers
; ---------------------------------------------------------------------------

mapinittbl:	; disasm: LevelHeaders

lhead:	macro plc1,lvlgfx,plc2,sixteen,twofivesix,music,pal
		dc.l (plc1<<24)+lvlgfx
		dc.l (plc2<<24)+sixteen
		dc.l twofivesix
		dc.b 0, music, pal, pal
		endm

; 1st PLC, level gfx (unused), 2nd PLC, 16x16 data, 256x256 data,
; music (unused), palette (unused), palette

;			1st PLC				2nd PLC				256x256 data			palette
;					level gfx*			16x16 data			music*

		lhead	plcid_GHZ,	zone1cg,	plcid_GHZ2,	zone1blk,	zone1map,	bgm_GHZ,	palid_GHZ	; Green Hill
		lhead	plcid_LZ,	zone2cg,		plcid_LZ2,	zone2blk,	zone2map,	bgm_LZ,		palid_LZ	; Labyrinth
		lhead	plcid_MZ,	zone3cg,		plcid_MZ2,	zone3blk,	zone3map,	bgm_MZ,		palid_MZ	; Marble
		lhead	plcid_SLZ,	zone4cg,	plcid_SLZ2,	zone4blk,	zone4map,	bgm_SLZ,	palid_SLZ	; Star Light
		lhead	plcid_SYZ,	zone5cg,	plcid_SYZ2,	zone5blk,	zone5map,	bgm_SYZ,	palid_SYZ	; Spring Yard
		lhead	plcid_SBZ,	zone6cg,	plcid_SBZ2,	zone6blk,	zone6map,	bgm_SBZ,	palid_SBZ1	; Scrap Brain
		zonewarning mapinittbl,$10
		lhead	0,		zone1cg,	0,		zone1blk,	zone1map,	bgm_SBZ,	palid_Ending	; Ending
		even

;	* music and level gfx are actually set elsewhere, so these values are useless

; ---- end _inc/LevelHeaders.asm
; ---- begin _inc/Pattern Load Cues.asm
; ---------------------------------------------------------------------------
; Pattern load cues
; ---------------------------------------------------------------------------
divdevtbl:	; disasm: ArtLoadCues

ptr_PLC_Main:		dc.w PLC_Main-divdevtbl
ptr_PLC_Main2:		dc.w PLC_Main2-divdevtbl
ptr_PLC_Explode:	dc.w PLC_Explode-divdevtbl
ptr_PLC_GameOver:	dc.w PLC_GameOver-divdevtbl
PLC_Levels:
ptr_PLC_GHZ:		dc.w PLC_GHZ-divdevtbl
ptr_PLC_GHZ2:		dc.w PLC_GHZ2-divdevtbl
ptr_PLC_LZ:		dc.w PLC_LZ-divdevtbl
ptr_PLC_LZ2:		dc.w PLC_LZ2-divdevtbl
ptr_PLC_MZ:		dc.w PLC_MZ-divdevtbl
ptr_PLC_MZ2:		dc.w PLC_MZ2-divdevtbl
ptr_PLC_SLZ:		dc.w PLC_SLZ-divdevtbl
ptr_PLC_SLZ2:		dc.w PLC_SLZ2-divdevtbl
ptr_PLC_SYZ:		dc.w PLC_SYZ-divdevtbl
ptr_PLC_SYZ2:		dc.w PLC_SYZ2-divdevtbl
ptr_PLC_SBZ:		dc.w PLC_SBZ-divdevtbl
ptr_PLC_SBZ2:		dc.w PLC_SBZ2-divdevtbl
			zonewarning PLC_Levels,4
ptr_PLC_TitleCard:	dc.w PLC_TitleCard-divdevtbl
ptr_PLC_Boss:		dc.w PLC_Boss-divdevtbl
ptr_PLC_Signpost:	dc.w PLC_Signpost-divdevtbl
ptr_PLC_Warp:		dc.w PLC_Warp-divdevtbl
ptr_PLC_SpecialStage:	dc.w PLC_SpecialStage-divdevtbl
PLC_Animals:
ptr_PLC_GHZAnimals:	dc.w PLC_GHZAnimals-divdevtbl
ptr_PLC_LZAnimals:	dc.w PLC_LZAnimals-divdevtbl
ptr_PLC_MZAnimals:	dc.w PLC_MZAnimals-divdevtbl
ptr_PLC_SLZAnimals:	dc.w PLC_SLZAnimals-divdevtbl
ptr_PLC_SYZAnimals:	dc.w PLC_SYZAnimals-divdevtbl
ptr_PLC_SBZAnimals:	dc.w PLC_SBZAnimals-divdevtbl
			zonewarning PLC_Animals,2
ptr_PLC_SSResult:	dc.w PLC_SSResult-divdevtbl
ptr_PLC_Ending:		dc.w PLC_Ending-divdevtbl
ptr_PLC_TryAgain:	dc.w PLC_TryAgain-divdevtbl
ptr_PLC_EggmanSBZ2:	dc.w PLC_EggmanSBZ2-divdevtbl
ptr_PLC_FZBoss:		dc.w PLC_FZBoss-divdevtbl

	if CB_SceneryArt&CB_TestZone
ptr_PLC_TestScenery:	dc.w PLC_TestScenery-divdevtbl
plcid_TestScenery:	equ (ptr_PLC_TestScenery-divdevtbl)/2
	endif

plcm:	macro gfx,vram
		dc.l gfx
		dc.w (vram)*$20
		endm

; ---------------------------------------------------------------------------
; Pattern load cues - standard block 1
; ---------------------------------------------------------------------------
PLC_Main:	dc.w ((PLC_Mainend-PLC_Main-2)/6)-1
		plcm	savecg,   ArtTile_Lamppost      ; lamppost
		plcm	scorecg,    ArtTile_HUD           ; HUD
		plcm	playnocg,  ArtTile_Lives_Counter ; lives counter
		plcm	ringcg,   ArtTile_Ring          ; rings
		plcm	tencg, ArtTile_Points        ; points from enemy
PLC_Mainend:
; ---------------------------------------------------------------------------
; Pattern load cues - standard block 2
; ---------------------------------------------------------------------------
PLC_Main2:	dc.w ((PLC_Main2end-PLC_Main2-2)/6)-1
		plcm	itemcg, ArtTile_Monitor       ; monitors
		plcm	bariacg,   ArtTile_Shield        ; shield
		plcm	mutekicg,    ArtTile_Invincibility ; invincibility stars
PLC_Main2end:
; ---------------------------------------------------------------------------
; Pattern load cues - explosion
; ---------------------------------------------------------------------------
PLC_Explode:	dc.w ((PLC_Explodeend-PLC_Explode-2)/6)-1
		plcm	yararecg, ArtTile_Explosion ; explosion
PLC_Explodeend:
; ---------------------------------------------------------------------------
; Pattern load cues - game/time over
; ---------------------------------------------------------------------------
PLC_GameOver:	dc.w ((PLC_GameOverend-PLC_GameOver-2)/6)-1
		plcm	overcg, ArtTile_Game_Over ; game/time over
PLC_GameOverend:
; ---------------------------------------------------------------------------
; Pattern load cues - Green Hill
; ---------------------------------------------------------------------------
; The Test Stage foreground uses only the X bank. The second terrain
; stream is available for scenery while all enemy and debug art stays live.
GHZArtList:	macro terrain
		plcm	enkeicg,   ArtTile_Level                  ; GHZ main patterns
		plcm	terrain,   ArtTile_Level+$1CD             ; GHZ secondary patterns
		plcm	greencg,     ArtTile_GHZ_Flower_Stalk       ; flower stalk
		plcm	jyamacg,   ArtTile_GHZ_Purple_Rock        ; purple rock
		plcm	kanicg,  ArtTile_Crabmeat               ; crabmeat enemy
		plcm	hachicg,      ArtTile_Buzz_Bomber            ; buzz bomber enemy
		plcm	fishcg,   ArtTile_Chopper                ; chopper enemy
		plcm	kamerecg,   ArtTile_Newtron                ; newtron enemy
		plcm	musicg,   ArtTile_Moto_Bug               ; motobug enemy
		plcm	togecg,    ArtTile_Spikes                 ; spikes
		plcm	jumpcg,   ArtTile_Spring_Horizontal      ; horizontal spring
		plcm	jump2cg,   ArtTile_Spring_Vertical        ; vertical spring
		endm

PLC_GHZ:	dc.w ((PLC_GHZ2-PLC_GHZ-2)/6)-1
		GHZArtList zone1cg

PLC_GHZ2:	dc.w ((PLC_GHZ2end-PLC_GHZ2-2)/6)-1
		plcm	burankocg,     ArtTile_GHZ_MZ_Swing           ; swinging platform
		plcm	hashicg,    ArtTile_GHZ_Bridge             ; bridge
	if CB_LogArt=0
		plcm	togehcg2, ArtTile_GHZ_Spike_Pole         ; spiked pole
	endif
		plcm	tamacg,      ArtTile_GHZ_Giant_Ball         ; giant ball
		plcm	brkabecg,  ArtTile_GHZ_SLZ_Smashable_Wall ; breakable wall
		plcm	kagebcg,  ArtTile_GHZ_Edge_Wall          ; normal wall
	if CB_EnemyTest|CB_FHole|CB_SwitchDoor|CB_ACTTests|CB_Scenery|CB_TestZone
		plcm EnemyXcg,$3E8
	endif
PLC_GHZ2end:

	if CB_SceneryArt&CB_TestZone
PLC_TestScenery:	dc.w ((PLC_TestSceneryend-PLC_TestScenery-2)/6)-1
		GHZArtList CBSceneryCG
PLC_TestSceneryend:
	endif
; ---------------------------------------------------------------------------
; Pattern load cues - Labyrinth
; ---------------------------------------------------------------------------
PLC_LZ:		dc.w ((PLC_LZ2-PLC_LZ-2)/6)-1
		plcm	zone2cg,          ArtTile_Level              ; LZ main patterns
		plcm	iwacg,    ArtTile_LZ_Block_1         ; block
		plcm	sekichyucg,    ArtTile_LZ_Block_2         ; blocks
		plcm	mizucg,      ArtTile_LZ_Splash          ; waterfalls and splash
		plcm	suimencg,       ArtTile_LZ_Water_Surface   ; water surface
		plcm	tetsukyucg, ArtTile_LZ_Spikeball_Chain ; spiked ball
		plcm	bencg,    ArtTile_LZ_Flapping_Door   ; flapping door
		plcm	awacg,     ArtTile_LZ_Bubbles         ; bubbles and numbers
		plcm	ugokudaicg,    ArtTile_LZ_Moving_Block    ; block
		plcm	tobiracg,     ArtTile_LZ_Door            ; vertical door
		plcm	yacg,     ArtTile_LZ_Harpoon         ; harpoon
		plcm	moguracg,    ArtTile_Burrobot           ; burrobot enemy

PLC_LZ2:	dc.w ((PLC_LZ2end-PLC_LZ2-2)/6)-1
		plcm	boucg,      ArtTile_LZ_Pole            ; pole that breaks
		plcm	yukabcg,     ArtTile_LZ_Blocks          ; large horizontal door
		plcm	kassyacg,     ArtTile_LZ_Conveyor_Belt   ; wheel
		plcm	kazaricg,    ArtTile_LZ_Gargoyle        ; gargoyle head
	if (Revision=0)|CB_DrownSprite
		plcm	mogakicg,     ArtTile_LZ_Sonic_Drowning  ; Sonic holding his breath
	endif
		plcm	ukabuiwacg,    ArtTile_LZ_Rising_Platform ; rising platform
		plcm	unicg,    ArtTile_LZ_Orbinaut        ; orbinaut enemy
		plcm	fish2cg,        ArtTile_Jaws               ; jaws enemy
		plcm	switchcg,    ArtTile_Button             ; switch
		plcm	ukuishicg,        ArtTile_LZ_Cork            ; cork block
		plcm	togecg,      ArtTile_Spikes             ; spikes
		plcm	jumpcg,     ArtTile_Spring_Horizontal  ; horizontal spring
		plcm	jump2cg,     ArtTile_Spring_Vertical    ; vertical spring
PLC_LZ2end:
; ---------------------------------------------------------------------------
; Pattern load cues - Marble
; ---------------------------------------------------------------------------
PLC_MZ:		dc.w ((PLC_MZ2-PLC_MZ-2)/6)-1
		plcm	zone3cg,       ArtTile_Level              ; MZ main patterns
		plcm	fecg,  ArtTile_MZ_Spike_Stomper   ; metal blocks
		plcm	firecg,   ArtTile_MZ_Fireball        ; fireballs
		plcm	burankocg,    ArtTile_GHZ_MZ_Swing       ; swinging platform
		plcm	ochicg,  ArtTile_MZ_Glass_Pillar    ; green glassy block
		plcm	yogancg,     ArtTile_MZ_Lava            ; lava
		plcm	hachicg,     ArtTile_Buzz_Bomber        ; buzz bomber enemy
		plcm	yadocg,   ArtTile_Yadrin             ; yadrin enemy
		plcm	batcg,  ArtTile_Basaran            ; basaran enemy
		plcm	imocg,    ArtTile_MZ_SYZ_Caterkiller ; caterkiller enemy
	if CB_Splats
		plcm	usacg, ArtTile_MZ_Splats
	endif

PLC_MZ2:	dc.w ((PLC_MZ2end-PLC_MZ2-2)/6)-1
		plcm	swichcg, ArtTile_Button+4           ; switch
		plcm	togecg,   ArtTile_Spikes             ; spikes
		plcm	jumpcg,  ArtTile_Spring_Horizontal  ; horizontal spring
		plcm	jump2cg,  ArtTile_Spring_Vertical    ; vertical spring
		plcm	blockcg,  ArtTile_MZ_Block           ; green stone block
	if CB_MarbleTests
		plcm MarbleXcg,$371
	endif
PLC_MZ2end:
; ---------------------------------------------------------------------------
; Pattern load cues - Star Light
; ---------------------------------------------------------------------------
PLC_SLZ:	dc.w ((PLC_SLZ2-PLC_SLZ-2)/6)-1
		plcm	zone4cg,       ArtTile_Level                    ; SLZ main patterns
		plcm	brobocg,      ArtTile_Bomb                     ; bomb enemy
		plcm	unicg,  ArtTile_SLZ_Orbinaut             ; orbinaut enemy
	if CB_Splats
		plcm	usacg,  ArtTile_Splats                   ; Code Book: Splats, in the "*$448" hole
	endif
		plcm	firecg,    ArtTile_SLZ_Fireball             ; fireballs
		plcm	break4,  ArtTile_SLZ_Collapsing_Floor     ; block
		plcm	kowarecg,   ArtTile_GHZ_SLZ_Smashable_Wall+4 ; breakable wall
		plcm	togecg,    ArtTile_Spikes                   ; spikes
		plcm	jumpcg,   ArtTile_Spring_Horizontal        ; horizontal spring
		plcm	jump2cg,   ArtTile_Spring_Vertical          ; vertical spring

PLC_SLZ2:	dc.w ((PLC_SLZ2end-PLC_SLZ2-2)/6)-1
		plcm	sisoocg,    ArtTile_SLZ_Seesaw                ; seesaw
		plcm	senpukicg,       ArtTile_SLZ_Fan                   ; fan
		plcm	hashiracg,     ArtTile_SLZ_Pylon                 ; foreground pylon
		plcm	burancocg,  ArtTile_SLZ_Swing                 ; swinging platform
		plcm	hassyacg, ArtTile_SLZ_Fireball_Launcher     ; fireball launcher
		plcm	sballcg,  ArtTile_SLZ_Spikeball             ; spikeball
PLC_SLZ2end:
; ---------------------------------------------------------------------------
; Pattern load cues - Spring Yard
; ---------------------------------------------------------------------------
PLC_SYZ:	dc.w ((PLC_SYZ2-PLC_SYZ-2)/6)-1
		plcm	zone5cg,       ArtTile_Level               ; SYZ main patterns
		plcm	kanicg,  ArtTile_Crabmeat            ; crabmeat enemy
		plcm	hachicg,      ArtTile_Buzz_Bomber         ; buzz bomber enemy
		plcm	yadocg,    ArtTile_Yadrin              ; yadrin enemy
		plcm	arumacg,    ArtTile_Roller              ; roller enemy

PLC_SYZ2:	dc.w ((PLC_SYZ2end-PLC_SYZ2-2)/6)-1
		plcm	bobincg,    ArtTile_SYZ_Bumper          ; bumper
		plcm	fetamacg, ArtTile_SYZ_Big_Spikeball   ; large spikeball
		plcm	tekyucg, ArtTile_SYZ_Spikeball_Chain ; small spikeball
		plcm	imocg,     ArtTile_MZ_SYZ_Caterkiller  ; caterkiller enemy
		plcm	switchcg,  ArtTile_Button              ; switch
		plcm	togecg,    ArtTile_Spikes              ; spikes
		plcm	jumpcg,   ArtTile_Spring_Horizontal   ; horizontal spring
		plcm	jump2cg,   ArtTile_Spring_Vertical     ; vertical spring
PLC_SYZ2end:
; ---------------------------------------------------------------------------
; Pattern load cues - Scrap Brain
; ---------------------------------------------------------------------------
PLC_SBZ:	dc.w ((PLC_SBZ2-PLC_SBZ-2)/6)-1
		plcm	zone6cg,       ArtTile_Level                   ; SBZ main patterns
		plcm	spcg,   ArtTile_SBZ_Moving_Block_Short  ; moving platform and stomper
		plcm	door6cg,  ArtTile_SBZ_Door                ; door
		plcm	yukaicg,    ArtTile_SBZ_Girder              ; girder
		plcm	butacg,   ArtTile_Ball_Hog                ; ball hog enemy
		plcm	rkagecg, ArtTile_SBZ_Disc                ; spot on large wheel
		plcm	mawaricg, ArtTile_SBZ_Junction            ; wheel that grabs Sonic
		plcm	fetamacg, ArtTile_SBZ_Swing               ; large spikeball
		plcm	nokocg,    ArtTile_SBZ_Saw                 ; pizza cutter
		plcm	fire6cg, ArtTile_SBZ_Flamethrower        ; flaming pipe
		plcm	dai6cg,  ArtTile_SBZ_Collapsing_Floor    ; collapsing floor
		plcm	yukaecg,  ArtTile_SBZ_Vanishing_Block     ; vanishing block

PLC_SBZ2:	dc.w ((PLC_SBZ2end-PLC_SBZ2-2)/6)-1
		plcm	imocg,      ArtTile_SBZ_Caterkiller        ; caterkiller enemy
		plcm	brobocg,       ArtTile_Bomb                   ; bomb enemy
		plcm	unicg,   ArtTile_SBZ_Orbinaut           ; orbinaut enemy
		plcm	yukagcg, ArtTile_SBZ_Moving_Block_Long  ; floor that slides away
		plcm	yukahcg,   ArtTile_SBZ_Horizontal_Door    ; horizontal door
		plcm	elecg,   ArtTile_SBZ_Electric_Orb       ; electric orb
		plcm	pyukacg,   ArtTile_SBZ_Trap_Door          ; trapdoor
		plcm	dai6cg,   ArtTile_SBZ_Collapsing_Floor+4 ; collapsing floor
		plcm	yukafcg,  ArtTile_SBZ_Spinning_Platform  ; small spinning platform
		plcm	switchcg,   ArtTile_Button                 ; switch
		plcm	togecg,     ArtTile_Spikes                 ; spikes
		plcm	jumpcg,    ArtTile_Spring_Horizontal      ; horizontal spring
		plcm	jump2cg,    ArtTile_Spring_Vertical        ; vertical spring
PLC_SBZ2end:
; ---------------------------------------------------------------------------
; Pattern load cues - title card
; ---------------------------------------------------------------------------
PLC_TitleCard:	dc.w ((PLC_TitleCardend-PLC_TitleCard-2)/6)-1
		plcm	zonecg, ArtTile_Title_Card
PLC_TitleCardend:
; ---------------------------------------------------------------------------
; Pattern load cues - act 3 boss
; ---------------------------------------------------------------------------
PLC_Boss:	dc.w ((PLC_Bossend-PLC_Boss-2)/6)-1
		plcm	boss1cg,   ArtTile_Eggman           ; Eggman main patterns
		plcm	boss2cg,  ArtTile_Eggman_Weapons   ; Eggman's weapons
		plcm	masincg,   ArtTile_Prison_Capsule   ; prison capsule
		plcm	brobocg,     ArtTile_Eggman_Spikeball ; bomb enemy (gets overwritten)
		plcm	sballcg, ArtTile_Eggman_Spikeball ; spikeball (SLZ boss)
		plcm	bfirecg,  ArtTile_Eggman_Exhaust   ; exhaust flame
PLC_Bossend:
; ---------------------------------------------------------------------------
; Pattern load cues - act 1/2 signpost
; ---------------------------------------------------------------------------
PLC_Signpost:	dc.w ((PLC_Signpostend-PLC_Signpost-2)/6)-1
		plcm	golecg, ArtTile_Signpost         ; signpost
		plcm	btencg,    ArtTile_Hidden_Points    ; hidden bonus points
		plcm	ebigringcg, ArtTile_Giant_Ring_Flash ; giant ring flash effect
PLC_Signpostend:
; ---------------------------------------------------------------------------
; Pattern load cues - beta special stage warp effect
; ---------------------------------------------------------------------------
PLC_Warp:
	if (Revision=0)|CB_ProtoRingWarp
		dc.w ((PLC_Warpend-PLC_Warp-2)/6)-1
		plcm	backtocg, ArtTile_Warp
	endif
PLC_Warpend:
; ---------------------------------------------------------------------------
; Pattern load cues - special stage
; ---------------------------------------------------------------------------
PLC_SpecialStage:	dc.w ((PLC_SpeStageend-PLC_SpecialStage-2)/6)-1
		plcm	spawacg,  ArtTile_SS_Background_Clouds ; bubble and cloud background
		plcm	tilecg,   ArtTile_SS_Background_Fish   ; bird and fish background
		plcm	metalcg,    ArtTile_SS_Wall              ; walls
		plcm	bobincg,     ArtTile_SS_Bumper            ; bumper
		plcm	spgolecg,     ArtTile_SS_Goal              ; GOAL block
		plcm	spupcg,   ArtTile_SS_Up_Down           ; UP and DOWN blocks
		plcm	sprevcg,   ArtTile_SS_R_Block           ; R block
		plcm	sp1upcg, ArtTile_SS_Extra_Life        ; 1UP block
		plcm	spefeccg,  ArtTile_SS_Emerald_Sparkle   ; emerald collection stars
		plcm	sphashcg, ArtTile_SS_Red_White_Block   ; red and white block
		plcm	derucg,    ArtTile_SS_Ghost_Block       ; ghost block
		plcm	warpcg,   ArtTile_SS_W_Block           ; W block
		plcm	breakcg,    ArtTile_SS_Glass             ; glass block
		plcm	sphouscg,  ArtTile_SS_Emerald           ; emeralds
		plcm	spzon1cg,    ArtTile_SS_Zone_1            ; ZONE 1 block
		plcm	spzon2cg,    ArtTile_SS_Zone_2            ; ZONE 2 block
		plcm	spzon3cg,    ArtTile_SS_Zone_3            ; ZONE 3 block
PLC_SpeStageend:
		; Unused
		plcm	spzon4cg,    ArtTile_SS_Zone_4            ; ZONE 4 block
		plcm	spzon5cg,    ArtTile_SS_Zone_5            ; ZONE 5 block
		plcm	spzon6cg,    ArtTile_SS_Zone_6            ; ZONE 6 block
; ---------------------------------------------------------------------------
; Pattern load cues - GHZ animals
; ---------------------------------------------------------------------------
PLC_GHZAnimals:	dc.w ((PLC_GHZAnimalsend-PLC_GHZAnimals-2)/6)-1
		plcm	usagicg, ArtTile_Animal_1 ; rabbit
		plcm	fliccg, ArtTile_Animal_2 ; flicky
PLC_GHZAnimalsend:
; ---------------------------------------------------------------------------
; Pattern load cues - LZ animals
; ---------------------------------------------------------------------------
PLC_LZAnimals:	dc.w ((PLC_LZAnimalsend-PLC_LZAnimals-2)/6)-1
		plcm	pengcg, ArtTile_Animal_1 ; penguin
		plcm	azarcg,    ArtTile_Animal_2 ; seal
PLC_LZAnimalsend:
; ---------------------------------------------------------------------------
; Pattern load cues - MZ animals
; ---------------------------------------------------------------------------
PLC_MZAnimals:	dc.w ((PLC_MZAnimalsend-PLC_MZAnimals-2)/6)-1
		plcm	risucg, ArtTile_Animal_1 ; squirrel
		plcm	azarcg,     ArtTile_Animal_2 ; seal
PLC_MZAnimalsend:
; ---------------------------------------------------------------------------
; Pattern load cues - SLZ animals
; ---------------------------------------------------------------------------
PLC_SLZAnimals:	dc.w ((PLC_SLZAnimalsend-PLC_SLZAnimals-2)/6)-1
		plcm	fbutacg,    ArtTile_Animal_1 ; pig
		plcm	fliccg, ArtTile_Animal_2 ; flicky
PLC_SLZAnimalsend:
; ---------------------------------------------------------------------------
; Pattern load cues - SYZ animals
; ---------------------------------------------------------------------------
PLC_SYZAnimals:	dc.w ((PLC_SYZAnimalsend-PLC_SYZAnimals-2)/6)-1
		plcm	fbutacg,     ArtTile_Animal_1 ; pig
		plcm	niwacg, ArtTile_Animal_2 ; chicken
PLC_SYZAnimalsend:
; ---------------------------------------------------------------------------
; Pattern load cues - SBZ animals
; ---------------------------------------------------------------------------
PLC_SBZAnimals:	dc.w ((PLC_SBZAnimalsend-PLC_SBZAnimals-2)/6)-1
		plcm	usagicg,  ArtTile_Animal_1 ; rabbit
		plcm	niwacg, ArtTile_Animal_2 ; chicken
PLC_SBZAnimalsend:
; ---------------------------------------------------------------------------
; Pattern load cues - special stage results screen
; ---------------------------------------------------------------------------
PLC_SSResult:dc.w ((PLC_SpeStResultend-PLC_SSResult-2)/6)-1
		plcm	chaoscg,  ArtTile_SS_Results_Emeralds ; emeralds
		plcm	sdsoniccg, ArtTile_Mini_Sonic          ; mini Sonic
PLC_SpeStResultend:
; ---------------------------------------------------------------------------
; Pattern load cues - ending sequence
; ---------------------------------------------------------------------------
PLC_Ending:	dc.w ((PLC_Endingend-PLC_Ending-2)/6)-1
		plcm	enkeicg,   ArtTile_Level            ; GHZ main patterns
		plcm	zone1cg,   ArtTile_Level+$1CD       ; GHZ secondary patterns
		plcm	greencg,     ArtTile_GHZ_Flower_Stalk ; flower stalk
		plcm	endblkcg, ArtTile_Ending_Flowers   ; flowers
		plcm	edchaoscg,     ArtTile_Ending_Emeralds  ; emeralds
		plcm	endplaycg,  ArtTile_Ending_Sonic     ; Sonic
	if Revision=0
		plcm	Nem_EndEggman, ArtTile_Ending_Eggman    ; Eggman's death (unused)
	endif
		plcm	usagicg,    ArtTile_Ending_Rabbit    ; rabbit
		plcm	niwacg,   ArtTile_Ending_Chicken   ; chicken
		plcm	pengcg,   ArtTile_Ending_Penguin   ; penguin
		plcm	azarcg,      ArtTile_Ending_Seal      ; seal
		plcm	fbutacg,       ArtTile_Ending_Pig       ; pig
		plcm	fliccg,    ArtTile_Ending_Flicky    ; flicky
		plcm	risucg,  ArtTile_Ending_Squirrel  ; squirrel
		plcm	rogocg,    ArtTile_Ending_STH       ; "SONIC THE HEDGEHOG"
PLC_Endingend:
; ---------------------------------------------------------------------------
; Pattern load cues - "TRY AGAIN" and "END" screens
; ---------------------------------------------------------------------------
PLC_TryAgain:	dc.w ((PLC_TryAgainend-PLC_TryAgain-2)/6)-1
		plcm	edchaoscg,      ArtTile_Try_Again_Emeralds ; emeralds
		plcm	endbosscg,   ArtTile_Try_Again_Eggman   ; Eggman
		plcm	staffcg, ArtTile_Credits_Font       ; credits alphabet
PLC_TryAgainend:
; ---------------------------------------------------------------------------
; Pattern load cues - Eggman on SBZ 2
; ---------------------------------------------------------------------------
; [DEVTBL.ASM:483] 最後の一歩手前の中ボスだ！！
;     “It’s the mid-boss one step before the very last!!”
PLC_EggmanSBZ2:	dc.w ((PLC_EggmanSBZ2end-PLC_EggmanSBZ2-2)/6)-1
		plcm	yukaecg,   ArtTile_Eggman_Trap_Floor ; block
		plcm	boss7cg, ArtTile_Eggman            ; Eggman
		plcm	switchcg,   ArtTile_Eggman_Button-4   ; switch
PLC_EggmanSBZ2end:
; ---------------------------------------------------------------------------
; Pattern load cues - final boss
; ---------------------------------------------------------------------------
; [DEVTBL.ASM:490] 最後の決戦だ！！
;     “It’s the final showdown!!”
PLC_FZBoss:	dc.w ((PLC_FZBossend-PLC_FZBoss-2)/6)-1
		plcm	b7legcg,   ArtTile_FZ_Eggman_Fleeing    ; Eggman after boss
		plcm	pistoncg,     ArtTile_FZ_Boss              ; FZ boss
		plcm	boss1cg,     ArtTile_Eggman               ; Eggman main patterns
		plcm	boss7cg, ArtTile_FZ_Eggman_No_Vehicle ; Eggman without ship
		plcm	bfirecg,    ArtTile_Eggman_Exhaust       ; exhaust flame
PLC_FZBossend:

; ---------------------------------------------------------------------------
; Pattern load cue IDs
; ---------------------------------------------------------------------------
plcid_Main:		equ (ptr_PLC_Main-divdevtbl)/2	; 0
plcid_Main2:		equ (ptr_PLC_Main2-divdevtbl)/2	; 1
plcid_Explode:		equ (ptr_PLC_Explode-divdevtbl)/2	; 2
plcid_GameOver:		equ (ptr_PLC_GameOver-divdevtbl)/2	; 3
plcid_GHZ:		equ (ptr_PLC_GHZ-divdevtbl)/2		; 4
plcid_GHZ2:		equ (ptr_PLC_GHZ2-divdevtbl)/2	; 5
plcid_LZ:		equ (ptr_PLC_LZ-divdevtbl)/2		; 6
plcid_LZ2:		equ (ptr_PLC_LZ2-divdevtbl)/2		; 7
plcid_MZ:		equ (ptr_PLC_MZ-divdevtbl)/2		; 8
plcid_MZ2:		equ (ptr_PLC_MZ2-divdevtbl)/2		; 9
plcid_SLZ:		equ (ptr_PLC_SLZ-divdevtbl)/2		; $A
plcid_SLZ2:		equ (ptr_PLC_SLZ2-divdevtbl)/2	; $B
plcid_SYZ:		equ (ptr_PLC_SYZ-divdevtbl)/2		; $C
plcid_SYZ2:		equ (ptr_PLC_SYZ2-divdevtbl)/2	; $D
plcid_SBZ:		equ (ptr_PLC_SBZ-divdevtbl)/2		; $E
plcid_SBZ2:		equ (ptr_PLC_SBZ2-divdevtbl)/2	; $F
plcid_TitleCard:	equ (ptr_PLC_TitleCard-divdevtbl)/2	; $10
plcid_Boss:		equ (ptr_PLC_Boss-divdevtbl)/2	; $11
plcid_Signpost:		equ (ptr_PLC_Signpost-divdevtbl)/2	; $12
plcid_Warp:		equ (ptr_PLC_Warp-divdevtbl)/2	; $13
plcid_SpecialStage:	equ (ptr_PLC_SpecialStage-divdevtbl)/2 ; $14
plcid_GHZAnimals:	equ (ptr_PLC_GHZAnimals-divdevtbl)/2	; $15
plcid_LZAnimals:	equ (ptr_PLC_LZAnimals-divdevtbl)/2	; $16
plcid_MZAnimals:	equ (ptr_PLC_MZAnimals-divdevtbl)/2	; $17
plcid_SLZAnimals:	equ (ptr_PLC_SLZAnimals-divdevtbl)/2	; $18
plcid_SYZAnimals:	equ (ptr_PLC_SYZAnimals-divdevtbl)/2	; $19
plcid_SBZAnimals:	equ (ptr_PLC_SBZAnimals-divdevtbl)/2	; $1A
plcid_SSResult:		equ (ptr_PLC_SSResult-divdevtbl)/2	; $1B
plcid_Ending:		equ (ptr_PLC_Ending-divdevtbl)/2	; $1C
plcid_TryAgain:		equ (ptr_PLC_TryAgain-divdevtbl)/2	; $1D
plcid_EggmanSBZ2:	equ (ptr_PLC_EggmanSBZ2-divdevtbl)/2	; $1E
plcid_FZBoss:		equ (ptr_PLC_FZBoss-divdevtbl)/2	; $1F

; ---- end _inc/Pattern Load Cues.asm

