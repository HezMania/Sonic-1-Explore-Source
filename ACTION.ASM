; ===========================================================================
; ACTION.ASM
; Original file date 1991-04-29, ROM range 00D9C6-00DF67 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---------------------------------------------------------------------------
; Object code execution subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


action:	; disasm: ExecuteObjects
		lea	(playerwk).w,a0 ; set address for object RAM
		moveq	#(playerwk_end-playerwk)/actwide-1,d7
		moveq	#0,d0
		cmpi.b	#6,(v_player+r_no0).w
		bhs.s	loc_D362

loc_D348:
		move.b	actno(a0),d0		; load object number from RAM
		beq.s	loc_D358
		add.w	d0,d0
		add.w	d0,d0
		movea.l	Obj_Index-4(pc,d0.w),a1
		jsr	(a1)		; run the object's code
		moveq	#0,d0

loc_D358:
		lea	actwide(a0),a0	; next object
		dbf	d7,loc_D348
		rts
; ===========================================================================

loc_D362:
	if FixBugs
		; Correct Drowning bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
		cmpi.b	#$A,(v_player+r_no0).w	; Has Sonic drowned?
		beq.s	loc_D348			; If so, run objects a little longer
	endif
		moveq	#(v_lvlobjspace-playerwk)/actwide-1,d7
		bsr.s	loc_D348
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d7

loc_D368:
		moveq	#0,d0
		move.b	actno(a0),d0
		beq.s	loc_D378
		tst.b	actflg(a0)
		bpl.s	loc_D378
		bsr.w	actionsub

loc_D378:
		lea	actwide(a0),a0

loc_D37C:
		dbf	d7,loc_D368
		rts
; End of function ExecuteObjects

; ===========================================================================
; ---------------------------------------------------------------------------
; Object pointers
; ---------------------------------------------------------------------------
Obj_Index:
; ---- begin _inc/Object Pointers.asm
; ---------------------------------------------------------------------------
; Object pointers
; ---------------------------------------------------------------------------
ptr_SonicPlayer:	dc.l play00	; $01
	if CB_EnemyTest
ptr_Obj02:		dc.l enemy00
	else
ptr_Obj02:		dc.l speedset
	endif
	if CB_EnemyTest
ptr_Obj03:		dc.l enemy01
	else
ptr_Obj03:		dc.l speedset
	endif
	if CB_FHole
ptr_Obj04:		dc.l CBHole
	else
ptr_Obj04:		dc.l speedset
	endif
	if CB_SwitchDoor
ptr_Obj05:		dc.l CBGate
	else
ptr_Obj05:		dc.l speedset
	endif
	if CB_ACTTests|CB_Scenery
ptr_Obj06:		dc.l CBTestSprite
	else
ptr_Obj06:		dc.l speedset
	endif
	if CB_MarbleTests
ptr_Obj07:		dc.l CBMarble
	else
ptr_Obj07:		dc.l speedset
	endif
ptr_Splash:		dc.l mizuhane		; $08
ptr_SonicSpecial:	dc.l play01
ptr_DrownCount:		dc.l plawa
ptr_Pole:		dc.l bou
ptr_FlapDoor:		dc.l ben
ptr_Signpost:		dc.l gole
ptr_TitleSonic:		dc.l advasp0
ptr_PSBTM:		dc.l advasp1
ptr_Obj10:		dc.l play02		; $10
ptr_Bridge:		dc.l hashi
ptr_SpinningLight:	dc.l signal
ptr_LavaMaker:		dc.l mfire
ptr_LavaBall:		dc.l fire
ptr_SwingingPlatform:	dc.l buranko
ptr_Harpoon:		dc.l yari
ptr_Helix:		dc.l thashi
ptr_BasicPlatform:	dc.l shima	; $18
ptr_Obj19:		dc.l ball
ptr_CollapseLedge:	dc.l break
ptr_WaterSurface:	dc.l water
ptr_Scenery:		dc.l bgspr
ptr_MagicSwitch:	dc.l switch
ptr_BallHog:		dc.l buta
ptr_Crabmeat:		dc.l kani
ptr_Cannonball:		dc.l bbomb		; $20
ptr_HUD:		dc.l score
ptr_BuzzBomber:		dc.l hachi
ptr_Missile:		dc.l htama
ptr_MissileDissolve:	dc.l bakuha
ptr_Rings:		dc.l ring
ptr_Monitor:		dc.l item
ptr_ExplosionItem:	dc.l yarare
ptr_Animals:		dc.l usagi		; $28
ptr_Points:		dc.l tensuu
ptr_AutoDoor:		dc.l door
ptr_Chopper:		dc.l fish
ptr_Jaws:		dc.l fish2
ptr_Burrobot:		dc.l mogura
ptr_PowerUp:		dc.l item2
ptr_LargeGrass:		dc.l yuka
ptr_GlassBlock:		dc.l ochi		; $30
ptr_ChainStomp:		dc.l turi
ptr_Button:		dc.l switch2
ptr_PushBlock:		dc.l box
ptr_TitleCard:		dc.l zone
ptr_GrassFire:		dc.l yfire
ptr_Spikes:		dc.l toge
ptr_RingLoss:		dc.l flyring
ptr_ShieldItem:		dc.l baria		; $38
ptr_GameOverCard:	dc.l gameover
ptr_GotThroughCard:	dc.l stclear
ptr_PurpleRock:		dc.l jyama
ptr_SmashWall:		dc.l brkabe
ptr_BossGreenHill:	dc.l boss1
ptr_Prison:		dc.l masin
ptr_ExplosionBomb:	dc.l yarare2
ptr_MotoBug:		dc.l musi		; $40
ptr_Springs:		dc.l sjump
ptr_Newtron:		dc.l kamere
ptr_Roller:		dc.l aruma
ptr_EdgeWalls:		dc.l kageb
ptr_SideStomp:		dc.l yturi
ptr_MarbleBrick:	dc.l fblock
ptr_Bumper:		dc.l bobin
ptr_BossBall:		dc.l btama		; $48
ptr_WaterSound:		dc.l taki
ptr_VanishSonic:	dc.l backto
ptr_GiantRing:		dc.l bigring
ptr_GeyserMaker:	dc.l myogan
ptr_LavaGeyser:		dc.l yogan
ptr_LavaWall:		dc.l yogan2
ptr_Obj4F:		dc.l usa
ptr_Yadrin:		dc.l yado		; $50
ptr_SmashBlock:		dc.l bryuka
ptr_MovingBlock:	dc.l dai
ptr_CollapseFloor:	dc.l break2
ptr_LavaTag:		dc.l yoganc
ptr_Basaran:		dc.l bat
ptr_FloatingBlock:	dc.l dai2
ptr_SpikeBall:		dc.l tekyu
ptr_BigSpikeBall:	dc.l fetama	; $58
ptr_Elevator:		dc.l elev
ptr_CirclingPlatform:	dc.l pedal
ptr_Staircase:		dc.l step
ptr_Pylon:		dc.l hashira
ptr_Fan:		dc.l fun
ptr_Seesaw:		dc.l sisoo
ptr_Bomb:		dc.l brobo
ptr_Orbinaut:		dc.l uni		; $60
ptr_LabyrinthBlock:	dc.l dai3
ptr_Gargoyle:		dc.l kazari
ptr_LabyrinthConvey:	dc.l kassya
ptr_Bubble:		dc.l awa
ptr_Waterfall:		dc.l mizu
ptr_Junction:		dc.l mawaru
ptr_RunningDisc:	dc.l haguruma
ptr_Conveyor:		dc.l belt		; $68
ptr_SpinPlatform:	dc.l pata
ptr_Saws:		dc.l noko
ptr_ScrapStomp:		dc.l dai4
ptr_VanishPlatform:	dc.l yukae
ptr_Flamethrower:	dc.l fire6
ptr_Electro:		dc.l ele
ptr_SpinConvey:		dc.l beltc
ptr_Girder:		dc.l yukai		; $70
ptr_Invisibarrier:	dc.l scoli
ptr_Teleport:		dc.l shooter
ptr_BossMarble:		dc.l boss3
ptr_BossFire:		dc.l b3fire
ptr_BossSpringYard:	dc.l boss5
ptr_BossBlock:		dc.l b5blk
ptr_BossLabyrinth:	dc.l boss2
ptr_Caterkiller:	dc.l imo	; $78
ptr_Lamppost:		dc.l save
ptr_BossStarLight:	dc.l boss4
ptr_BossSpikeball:	dc.l b4sball
ptr_RingFlash:		dc.l ebigring
ptr_HiddenBonus:	dc.l bten
ptr_SSResult:		dc.l spclear
ptr_SSRChaos:		dc.l chaos
ptr_ContScrItem:	dc.l cont	; $80
ptr_ContSonic:		dc.l contplay
ptr_ScrapEggman:	dc.l boss6
ptr_FalseFloor:		dc.l b6blk
ptr_EggmanCylinder:	dc.l piston
ptr_BossFinal:		dc.l boss7
ptr_BossPlasma:		dc.l lamp
ptr_EndSonic:		dc.l endpl
ptr_EndChaos:		dc.l edchaos		; $88
ptr_EndSTH:		dc.l rogo
ptr_CreditsText:	dc.l staff
ptr_EndEggman:		dc.l endboss
ptr_TryChaos:		dc.l edchaos2

speedset:	; disasm: NullObject
		;jmp	(DeleteObject).l	; It would be safer to have this instruction here, but instead it just falls through to ObjectFall

play00_act:		equ ((ptr_SonicPlayer-Obj_Index)/4)+1		; $01 [disasm: id_SonicPlayer]
act01_act:		equ ((ptr_Obj02-Obj_Index)/4)+1	; disasm: id_Obj02
act02_act:		equ ((ptr_Obj03-Obj_Index)/4)+1	; disasm: id_Obj03
act03_act:		equ ((ptr_Obj04-Obj_Index)/4)+1	; disasm: id_Obj04
act04_act:		equ ((ptr_Obj05-Obj_Index)/4)+1	; disasm: id_Obj05
act05_act:		equ ((ptr_Obj06-Obj_Index)/4)+1	; disasm: id_Obj06
act06_act:		equ ((ptr_Obj07-Obj_Index)/4)+1	; disasm: id_Obj07
mizuhane_act:		equ ((ptr_Splash-Obj_Index)/4)+1		; $08 [disasm: id_Splash]
play01_act:	equ ((ptr_SonicSpecial-Obj_Index)/4)+1	; disasm: id_SonicSpecial
plawa_act:		equ ((ptr_DrownCount-Obj_Index)/4)+1	; disasm: id_DrownCount
bou_act:		equ ((ptr_Pole-Obj_Index)/4)+1	; disasm: id_Pole
ben_act:		equ ((ptr_FlapDoor-Obj_Index)/4)+1	; disasm: id_FlapDoor
gole_act:		equ ((ptr_Signpost-Obj_Index)/4)+1	; disasm: id_Signpost
advasp0_act:		equ ((ptr_TitleSonic-Obj_Index)/4)+1	; disasm: id_TitleSonic
advasp1_act:		equ ((ptr_PSBTM-Obj_Index)/4)+1	; disasm: id_PSBTM
play02_act:		equ ((ptr_Obj10-Obj_Index)/4)+1			; $10 [disasm: id_Obj10]
hashi_act:		equ ((ptr_Bridge-Obj_Index)/4)+1	; disasm: id_Bridge
signal_act:	equ ((ptr_SpinningLight-Obj_Index)/4)+1	; disasm: id_SpinningLight
mfire_act:		equ ((ptr_LavaMaker-Obj_Index)/4)+1	; disasm: id_LavaMaker
fire_act:		equ ((ptr_LavaBall-Obj_Index)/4)+1	; disasm: id_LavaBall
buranko_act:	equ ((ptr_SwingingPlatform-Obj_Index)/4)+1	; disasm: id_SwingingPlatform
yari_act:		equ ((ptr_Harpoon-Obj_Index)/4)+1	; disasm: id_Harpoon
thashi_act:		equ ((ptr_Helix-Obj_Index)/4)+1	; disasm: id_Helix
shima_act:	equ ((ptr_BasicPlatform-Obj_Index)/4)+1		; $18 [disasm: id_BasicPlatform]
ball_act:		equ ((ptr_Obj19-Obj_Index)/4)+1	; disasm: id_Obj19
break_act:	equ ((ptr_CollapseLedge-Obj_Index)/4)+1	; disasm: id_CollapseLedge
water_act:	equ ((ptr_WaterSurface-Obj_Index)/4)+1	; disasm: id_WaterSurface
bgspr_act:		equ ((ptr_Scenery-Obj_Index)/4)+1	; disasm: id_Scenery
switch_act:		equ ((ptr_MagicSwitch-Obj_Index)/4)+1	; disasm: id_MagicSwitch
buta_act:		equ ((ptr_BallHog-Obj_Index)/4)+1	; disasm: id_BallHog
kani_act:		equ ((ptr_Crabmeat-Obj_Index)/4)+1	; disasm: id_Crabmeat
bbomb_act:		equ ((ptr_Cannonball-Obj_Index)/4)+1		; $20 [disasm: id_Cannonball]
score_act:			equ ((ptr_HUD-Obj_Index)/4)+1	; disasm: id_HUD
hachi_act:		equ ((ptr_BuzzBomber-Obj_Index)/4)+1	; disasm: id_BuzzBomber
htama_act:		equ ((ptr_Missile-Obj_Index)/4)+1	; disasm: id_Missile
bakuha_act:	equ ((ptr_MissileDissolve-Obj_Index)/4)+1	; disasm: id_MissileDissolve
ring_act:		equ ((ptr_Rings-Obj_Index)/4)+1	; disasm: id_Rings
item_act:		equ ((ptr_Monitor-Obj_Index)/4)+1	; disasm: id_Monitor
yarare_act:	equ ((ptr_ExplosionItem-Obj_Index)/4)+1	; disasm: id_ExplosionItem
usagi_act:		equ ((ptr_Animals-Obj_Index)/4)+1		; $28 [disasm: id_Animals]
tensuu_act:		equ ((ptr_Points-Obj_Index)/4)+1	; disasm: id_Points
door_act:		equ ((ptr_AutoDoor-Obj_Index)/4)+1	; disasm: id_AutoDoor
fish_act:		equ ((ptr_Chopper-Obj_Index)/4)+1	; disasm: id_Chopper
fish2_act:		equ ((ptr_Jaws-Obj_Index)/4)+1	; disasm: id_Jaws
mogura_act:		equ ((ptr_Burrobot-Obj_Index)/4)+1	; disasm: id_Burrobot
item2_act:		equ ((ptr_PowerUp-Obj_Index)/4)+1	; disasm: id_PowerUp
yuka_act:		equ ((ptr_LargeGrass-Obj_Index)/4)+1	; disasm: id_LargeGrass
ochi_act:		equ ((ptr_GlassBlock-Obj_Index)/4)+1		; $30 [disasm: id_GlassBlock]
turi_act:		equ ((ptr_ChainStomp-Obj_Index)/4)+1	; disasm: id_ChainStomp
switch2_act:		equ ((ptr_Button-Obj_Index)/4)+1	; disasm: id_Button
box_act:		equ ((ptr_PushBlock-Obj_Index)/4)+1	; disasm: id_PushBlock
zone_act:		equ ((ptr_TitleCard-Obj_Index)/4)+1	; disasm: id_TitleCard
yfire_act:		equ ((ptr_GrassFire-Obj_Index)/4)+1	; disasm: id_GrassFire
toge_act:		equ ((ptr_Spikes-Obj_Index)/4)+1	; disasm: id_Spikes
flyring_act:		equ ((ptr_RingLoss-Obj_Index)/4)+1	; disasm: id_RingLoss
baria_act:		equ ((ptr_ShieldItem-Obj_Index)/4)+1		; $38 [disasm: id_ShieldItem]
gameover_act:	equ ((ptr_GameOverCard-Obj_Index)/4)+1	; disasm: id_GameOverCard
stclear_act:	equ ((ptr_GotThroughCard-Obj_Index)/4)+1	; disasm: id_GotThroughCard
jyama_act:		equ ((ptr_PurpleRock-Obj_Index)/4)+1	; disasm: id_PurpleRock
brkabe_act:		equ ((ptr_SmashWall-Obj_Index)/4)+1	; disasm: id_SmashWall
boss1_act:	equ ((ptr_BossGreenHill-Obj_Index)/4)+1	; disasm: id_BossGreenHill
masin_act:		equ ((ptr_Prison-Obj_Index)/4)+1	; disasm: id_Prison
yarare2_act:	equ ((ptr_ExplosionBomb-Obj_Index)/4)+1	; disasm: id_ExplosionBomb
musi_act:		equ ((ptr_MotoBug-Obj_Index)/4)+1		; $40 [disasm: id_MotoBug]
sjump_act:		equ ((ptr_Springs-Obj_Index)/4)+1	; disasm: id_Springs
kamere_act:		equ ((ptr_Newtron-Obj_Index)/4)+1	; disasm: id_Newtron
aruma_act:		equ ((ptr_Roller-Obj_Index)/4)+1	; disasm: id_Roller
kageb_act:		equ ((ptr_EdgeWalls-Obj_Index)/4)+1	; disasm: id_EdgeWalls
yturi_act:		equ ((ptr_SideStomp-Obj_Index)/4)+1	; disasm: id_SideStomp
fblock_act:		equ ((ptr_MarbleBrick-Obj_Index)/4)+1	; disasm: id_MarbleBrick
bobin_act:		equ ((ptr_Bumper-Obj_Index)/4)+1	; disasm: id_Bumper
btama_act:		equ ((ptr_BossBall-Obj_Index)/4)+1		; $48 [disasm: id_BossBall]
taki_act:		equ ((ptr_WaterSound-Obj_Index)/4)+1	; disasm: id_WaterSound
backto_act:		equ ((ptr_VanishSonic-Obj_Index)/4)+1	; disasm: id_VanishSonic
bigring_act:		equ ((ptr_GiantRing-Obj_Index)/4)+1	; disasm: id_GiantRing
myogan_act:		equ ((ptr_GeyserMaker-Obj_Index)/4)+1	; disasm: id_GeyserMaker
yogan_act:		equ ((ptr_LavaGeyser-Obj_Index)/4)+1	; disasm: id_LavaGeyser
yogan2_act:		equ ((ptr_LavaWall-Obj_Index)/4)+1	; disasm: id_LavaWall
usa_act:		equ ((ptr_Obj4F-Obj_Index)/4)+1	; disasm: id_Obj4F
yado_act:		equ ((ptr_Yadrin-Obj_Index)/4)+1		; $50 [disasm: id_Yadrin]
bryuka_act:		equ ((ptr_SmashBlock-Obj_Index)/4)+1	; disasm: id_SmashBlock
dai_act:		equ ((ptr_MovingBlock-Obj_Index)/4)+1	; disasm: id_MovingBlock
break2_act:	equ ((ptr_CollapseFloor-Obj_Index)/4)+1	; disasm: id_CollapseFloor
yoganc_act:		equ ((ptr_LavaTag-Obj_Index)/4)+1	; disasm: id_LavaTag
bat_act:		equ ((ptr_Basaran-Obj_Index)/4)+1	; disasm: id_Basaran
dai2_act:	equ ((ptr_FloatingBlock-Obj_Index)/4)+1	; disasm: id_FloatingBlock
tekyu_act:		equ ((ptr_SpikeBall-Obj_Index)/4)+1	; disasm: id_SpikeBall
fetama_act:	equ ((ptr_BigSpikeBall-Obj_Index)/4)+1		; $58 [disasm: id_BigSpikeBall]
elev_act:		equ ((ptr_Elevator-Obj_Index)/4)+1	; disasm: id_Elevator
pedal_act:	equ ((ptr_CirclingPlatform-Obj_Index)/4)+1	; disasm: id_CirclingPlatform
step_act:		equ ((ptr_Staircase-Obj_Index)/4)+1	; disasm: id_Staircase
hashira_act:		equ ((ptr_Pylon-Obj_Index)/4)+1	; disasm: id_Pylon
fun_act:			equ ((ptr_Fan-Obj_Index)/4)+1	; disasm: id_Fan
sisoo_act:		equ ((ptr_Seesaw-Obj_Index)/4)+1	; disasm: id_Seesaw
brobo_act:		equ ((ptr_Bomb-Obj_Index)/4)+1	; disasm: id_Bomb
uni_act:		equ ((ptr_Orbinaut-Obj_Index)/4)+1		; $60 [disasm: id_Orbinaut]
dai3_act:	equ ((ptr_LabyrinthBlock-Obj_Index)/4)+1	; disasm: id_LabyrinthBlock
kazari_act:		equ ((ptr_Gargoyle-Obj_Index)/4)+1	; disasm: id_Gargoyle
kassya_act:	equ ((ptr_LabyrinthConvey-Obj_Index)/4)+1	; disasm: id_LabyrinthConvey
awa_act:		equ ((ptr_Bubble-Obj_Index)/4)+1	; disasm: id_Bubble
mizu_act:		equ ((ptr_Waterfall-Obj_Index)/4)+1	; disasm: id_Waterfall
mawaru_act:		equ ((ptr_Junction-Obj_Index)/4)+1	; disasm: id_Junction
haguruma_act:		equ ((ptr_RunningDisc-Obj_Index)/4)+1	; disasm: id_RunningDisc
belt_act:		equ ((ptr_Conveyor-Obj_Index)/4)+1		; $68 [disasm: id_Conveyor]
pata_act:	equ ((ptr_SpinPlatform-Obj_Index)/4)+1	; disasm: id_SpinPlatform
noko_act:		equ ((ptr_Saws-Obj_Index)/4)+1	; disasm: id_Saws
dai4_act:		equ ((ptr_ScrapStomp-Obj_Index)/4)+1	; disasm: id_ScrapStomp
yukae_act:	equ ((ptr_VanishPlatform-Obj_Index)/4)+1	; disasm: id_VanishPlatform
fire6_act:	equ ((ptr_Flamethrower-Obj_Index)/4)+1	; disasm: id_Flamethrower
ele_act:		equ ((ptr_Electro-Obj_Index)/4)+1	; disasm: id_Electro
beltc_act:		equ ((ptr_SpinConvey-Obj_Index)/4)+1	; disasm: id_SpinConvey
yukai_act:		equ ((ptr_Girder-Obj_Index)/4)+1		; $70 [disasm: id_Girder]
scoli_act:	equ ((ptr_Invisibarrier-Obj_Index)/4)+1	; disasm: id_Invisibarrier
shooter_act:		equ ((ptr_Teleport-Obj_Index)/4)+1	; disasm: id_Teleport
boss3_act:		equ ((ptr_BossMarble-Obj_Index)/4)+1	; disasm: id_BossMarble
b3fire_act:		equ ((ptr_BossFire-Obj_Index)/4)+1	; disasm: id_BossFire
boss5_act:	equ ((ptr_BossSpringYard-Obj_Index)/4)+1	; disasm: id_BossSpringYard
b5blk_act:		equ ((ptr_BossBlock-Obj_Index)/4)+1	; disasm: id_BossBlock
boss2_act:	equ ((ptr_BossLabyrinth-Obj_Index)/4)+1	; disasm: id_BossLabyrinth
imo_act:		equ ((ptr_Caterkiller-Obj_Index)/4)+1		; $78 [disasm: id_Caterkiller]
save_act:		equ ((ptr_Lamppost-Obj_Index)/4)+1	; disasm: id_Lamppost
boss4_act:	equ ((ptr_BossStarLight-Obj_Index)/4)+1	; disasm: id_BossStarLight
b4sball_act:	equ ((ptr_BossSpikeball-Obj_Index)/4)+1	; disasm: id_BossSpikeball
ebigring_act:		equ ((ptr_RingFlash-Obj_Index)/4)+1	; disasm: id_RingFlash
bten_act:		equ ((ptr_HiddenBonus-Obj_Index)/4)+1	; disasm: id_HiddenBonus
spclear_act:		equ ((ptr_SSResult-Obj_Index)/4)+1	; disasm: id_SSResult
chaos_act:		equ ((ptr_SSRChaos-Obj_Index)/4)+1	; disasm: id_SSRChaos
cont_act:		equ ((ptr_ContScrItem-Obj_Index)/4)+1		; $80 [disasm: id_ContScrItem]
contplay_act:		equ ((ptr_ContSonic-Obj_Index)/4)+1	; disasm: id_ContSonic
boss6_act:		equ ((ptr_ScrapEggman-Obj_Index)/4)+1	; disasm: id_ScrapEggman
b6blk_act:		equ ((ptr_FalseFloor-Obj_Index)/4)+1	; disasm: id_FalseFloor
piston_act:	equ ((ptr_EggmanCylinder-Obj_Index)/4)+1	; disasm: id_EggmanCylinder
boss7_act:		equ ((ptr_BossFinal-Obj_Index)/4)+1	; disasm: id_BossFinal
lamp_act:		equ ((ptr_BossPlasma-Obj_Index)/4)+1	; disasm: id_BossPlasma
endpl_act:		equ ((ptr_EndSonic-Obj_Index)/4)+1	; disasm: id_EndSonic
edchaos_act:		equ ((ptr_EndChaos-Obj_Index)/4)+1		; $88 [disasm: id_EndChaos]
rogo_act:		equ ((ptr_EndSTH-Obj_Index)/4)+1	; disasm: id_EndSTH
staff_act:		equ ((ptr_CreditsText-Obj_Index)/4)+1	; disasm: id_CreditsText
endboss_act:		equ ((ptr_EndEggman-Obj_Index)/4)+1	; disasm: id_EndEggman
edchaos2_act:		equ ((ptr_TryChaos-Obj_Index)/4)+1	; disasm: id_TryChaos

; ---- end _inc/Object Pointers.asm

; ---- begin _incObj/sub ObjectFall.asm
; ---------------------------------------------------------------------------
; Subroutine to make an object fall downwards, increasingly fast
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ObjectFall:
		move.l	xposi(a0),d2
		move.l	yposi(a0),d3
		move.w	xspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d2
		move.w	yspeed(a0),d0
		addi.w	#$38,yspeed(a0)	; increase vertical speed
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d3
		move.l	d2,xposi(a0)
		move.l	d3,yposi(a0)
		rts

; End of function ObjectFall

; ---- end _incObj/sub ObjectFall.asm
; ---- begin _incObj/sub SpeedToPos.asm
; ---------------------------------------------------------------------------
; Subroutine translating object speed to update object position
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


speedset2:	; disasm: SpeedToPos
		move.l	xposi(a0),d2
		move.l	yposi(a0),d3
		move.w	xspeed(a0),d0	; load horizontal speed
		ext.l	d0
		asl.l	#8,d0		; multiply speed by $100
		add.l	d0,d2		; add to x-axis position
		move.w	yspeed(a0),d0	; load vertical speed
		ext.l	d0
		asl.l	#8,d0		; multiply by $100
		add.l	d0,d3		; add to y-axis position
		move.l	d2,xposi(a0)	; update x-axis position
		move.l	d3,yposi(a0)	; update y-axis position
		rts

; End of function SpeedToPos

; ---- end _incObj/sub SpeedToPos.asm
; ---- begin _incObj/sub DisplaySprite.asm
; ---------------------------------------------------------------------------
; Subroutine to display a sprite/object, when a0 is the object RAM
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


actionsub:	; disasm: DisplaySprite
		lea	(pbuffer).w,a1
		move.w	sprpri(a0),d0 ; get sprite priority
		lsr.w	#1,d0
		andi.w	#$380,d0
		adda.w	d0,a1		; jump to position in queue
		cmpi.w	#$7E,(a1)	; is this part of the queue full?
		bhs.s	DSpr_Full	; if yes, branch
		addq.w	#2,(a1)		; increment sprite count
		adda.w	(a1),a1		; jump to empty position
		move.w	a0,(a1)		; insert RAM address for object

DSpr_Full:
		rts

; End of function DisplaySprite


; ---------------------------------------------------------------------------
; Subroutine to display a 2nd sprite/object, when a1 is the object RAM
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


actionsub2:	; disasm: DisplaySprite1
		lea	(pbuffer).w,a2
		move.w	sprpri(a1),d0
		lsr.w	#1,d0
		andi.w	#$380,d0
		adda.w	d0,a2
		cmpi.w	#$7E,(a2)
		bhs.s	DSpr1_Full
		addq.w	#2,(a2)
		adda.w	(a2),a2
		move.w	a1,(a2)

DSpr1_Full:
		rts

; End of function DisplaySprite1

; ---- end _incObj/sub DisplaySprite.asm
; ---- begin _incObj/sub DeleteObject.asm
; ---------------------------------------------------------------------------
; Subroutine to delete an object
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


frameout:	; disasm: DeleteObject
		movea.l	a0,a1		; move object RAM address to (a1)

frameout2:				; child objects are already in (a1) [disasm: DeleteChild]
		moveq	#0,d1
		moveq	#(actwide)/4-1,d0

DelObj_Loop:
		move.l	d1,(a1)+	; clear the object RAM
		dbf	d0,DelObj_Loop	; repeat for length of object RAM
		rts

; End of function DeleteObject

; ---- end _incObj/sub DeleteObject.asm

; ===========================================================================
BldSpr_ScrPos:	dc.l 0				; blank
		dc.l scra_h_posit&$FFFFFF	; main screen x-position
		dc.l scrb_h_posit&$FFFFFF	; background x-position 1
		dc.l scrz_h_posit&$FFFFFF	; background x-position 2
; ---------------------------------------------------------------------------
; Subroutine to convert mappings (etc) to proper Megadrive sprites
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


patset:	; disasm: BuildSprites
		lea	(sprbuf).w,a2 ; set address for sprite table
		moveq	#0,d5
		lea	(pbuffer).w,a4
		moveq	#7,d7

	.priorityLoop:
		tst.w	(a4)	; are there objects left to draw?
		beq.w	.nextPriority	; if not, branch
		moveq	#2,d6

	.objectLoop:
		movea.w	(a4,d6.w),a0	; load object ID
		tst.b	(a0)		; if null, branch
		beq.w	.skipObject
		bclr	#7,actflg(a0)		; set as not visible

		move.b	actflg(a0),d0
		move.b	d0,d4
		andi.w	#$C,d0		; get drawing coordinates
		beq.s	.screenCoords	; branch if 0 (screen coordinates)
		movea.l	BldSpr_ScrPos(pc,d0.w),a1
	; check object bounds
		moveq	#0,d0
		move.b	sprhsize(a0),d0
		move.w	xposi(a0),d3
		sub.w	(a1),d3
		move.w	d3,d1
		add.w	d0,d1
		bmi.w	.skipObject	; left edge out of bounds
		move.w	d3,d1
		sub.w	d0,d1
		cmpi.w	#320,d1
	if CB_Goggles
		bge.w	.skipObject
	else
		bge.s	.skipObject	; right edge out of bounds
	endif
		addi.w	#128,d3		; VDP sprites start at 128px

		btst	#4,d4		; is assume height flag on?
		beq.s	.assumeHeight	; if yes, branch
		moveq	#0,d0
		move.b	sprvs(a0),d0
		move.w	yposi(a0),d2
		sub.w	4(a1),d2
		move.w	d2,d1
		add.w	d0,d1
		bmi.s	.skipObject	; top edge out of bounds
		move.w	d2,d1
		sub.w	d0,d1
		cmpi.w	#224,d1
		bge.s	.skipObject
		addi.w	#128,d2		; VDP sprites start at 128px
		bra.s	.drawObject
; ===========================================================================

	.screenCoords:
		move.w	vposi(a0),d2	; special variable for screen Y
		move.w	xposi(a0),d3
		bra.s	.drawObject
; ===========================================================================

	.assumeHeight:
		move.w	yposi(a0),d2
		sub.w	4(a1),d2
		addi.w	#$80,d2
		cmpi.w	#$60,d2
		blo.s	.skipObject
		cmpi.w	#$180,d2
		bhs.s	.skipObject

	.drawObject:
	if CB_Goggles
		tst.b	(plpower_a).w
		beq.s	.noMask
		jsr	(CBDrawGoggles).l
.noMask:
	endif
		movea.l	patbase(a0),a1
		moveq	#0,d1
		btst	#5,d4		; is static mappings flag on?
		bne.s	.drawFrame	; if yes, branch
		move.b	patno(a0),d1
		add.b	d1,d1
		adda.w	(a1,d1.w),a1	; get mappings frame address
		move.b	(a1)+,d1	; number of sprite pieces
		subq.b	#1,d1
		bmi.s	.setVisible

	.drawFrame:
		bsr.w	BuildSpr_Draw	; write data from sprite pieces to buffer

	.setVisible:
		bset	#7,actflg(a0)		; set object as visible

	.skipObject:
		addq.w	#2,d6
		subq.w	#2,(a4)			; number of objects left
		bne.w	.objectLoop

	.nextPriority:
		lea	$80(a4),a4
		dbf	d7,.priorityLoop
		move.b	d5,(linkdata).w
		cmpi.b	#$50,d5
		beq.s	.spriteLimit
		move.l	#0,(a2)
		rts
; ===========================================================================

	.spriteLimit:
		move.b	#0,-5(a2)	; set last sprite link
		rts
; End of function BuildSprites


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


BuildSpr_Draw:
		movea.w	sproffset(a0),a3
	if CB_Goggles
CBPieceWithBase:
	endif
		btst	#0,d4
		bne.s	BuildSpr_FlipX
		btst	#1,d4
		bne.w	BuildSpr_FlipY
; End of function BuildSpr_Draw


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


spatsetsub:	; disasm: BuildSpr_Normal
		cmpi.b	#$50,d5		; check sprite limit
		beq.s	.return
		move.b	(a1)+,d0	; get y-offset
		ext.w	d0
		add.w	d2,d0		; add y-position
		move.w	d0,(a2)+	; write to buffer
		move.b	(a1)+,(a2)+	; write sprite size
		addq.b	#1,d5		; increase sprite counter
		move.b	d5,(a2)+	; set as sprite link
		move.b	(a1)+,d0	; get art tile
		lsl.w	#8,d0
		move.b	(a1)+,d0
		add.w	a3,d0		; add art tile offset
		move.w	d0,(a2)+	; write to buffer
		move.b	(a1)+,d0	; get x-offset
		ext.w	d0
		add.w	d3,d0		; add x-position
		andi.w	#$1FF,d0	; keep within 512px
		bne.s	.writeX
		addq.w	#1,d0

	.writeX:
		move.w	d0,(a2)+	; write to buffer
		dbf	d1,spatsetsub	; process next sprite piece

	.return:
		rts
; End of function BuildSpr_Normal

; ===========================================================================

BuildSpr_FlipX:
		btst	#1,d4		; is object also y-flipped?
		bne.w	BuildSpr_FlipXY	; if yes, branch

	.loop:
		cmpi.b	#$50,d5		; check sprite limit
		beq.s	.return
		move.b	(a1)+,d0	; y position
		ext.w	d0
		add.w	d2,d0
		move.w	d0,(a2)+
		move.b	(a1)+,d4	; size
		move.b	d4,(a2)+	
		addq.b	#1,d5		; link
		move.b	d5,(a2)+
		move.b	(a1)+,d0	; art tile
		lsl.w	#8,d0
		move.b	(a1)+,d0	
		add.w	a3,d0
		eori.w	#$800,d0	; toggle flip-x in VDP
		move.w	d0,(a2)+	; write to buffer
		move.b	(a1)+,d0	; get x-offset
		ext.w	d0
		neg.w	d0			; negate it
		add.b	d4,d4		; calculate flipped position by size
		andi.w	#$18,d4
		addq.w	#8,d4
		sub.w	d4,d0
		add.w	d3,d0
		andi.w	#$1FF,d0	; keep within 512px
		bne.s	.writeX
		addq.w	#1,d0

	.writeX:
		move.w	d0,(a2)+	; write to buffer
		dbf	d1,.loop		; process next sprite piece

	.return:
		rts
; ===========================================================================

BuildSpr_FlipY:
		cmpi.b	#$50,d5		; check sprite limit
		beq.s	.return
		move.b	(a1)+,d0	; get y-offset
		move.b	(a1),d4		; get size
		ext.w	d0
		neg.w	d0		; negate y-offset
		lsl.b	#3,d4	; calculate flip offset
		andi.w	#$18,d4
		addq.w	#8,d4
		sub.w	d4,d0
		add.w	d2,d0	; add y-position
		move.w	d0,(a2)+	; write to buffer
		move.b	(a1)+,(a2)+	; size
		addq.b	#1,d5
		move.b	d5,(a2)+	; link
		move.b	(a1)+,d0	; art tile
		lsl.w	#8,d0
		move.b	(a1)+,d0
		add.w	a3,d0
		eori.w	#$1000,d0	; toggle flip-y in VDP
		move.w	d0,(a2)+
		move.b	(a1)+,d0	; x-position
		ext.w	d0
		add.w	d3,d0
		andi.w	#$1FF,d0
		bne.s	.writeX
		addq.w	#1,d0

	.writeX:
		move.w	d0,(a2)+	; write to buffer
		dbf	d1,BuildSpr_FlipY	; process next sprite piece

	.return:
		rts
; ===========================================================================

BuildSpr_FlipXY:
		cmpi.b	#$50,d5		; check sprite limit
		beq.s	.return
		move.b	(a1)+,d0	; calculated flipped y
		move.b	(a1),d4
		ext.w	d0
		neg.w	d0
		lsl.b	#3,d4
		andi.w	#$18,d4
		addq.w	#8,d4
		sub.w	d4,d0
		add.w	d2,d0
		move.w	d0,(a2)+	; write to buffer
		move.b	(a1)+,d4	; size
		move.b	d4,(a2)+	; link
		addq.b	#1,d5
		move.b	d5,(a2)+	; art tile
		move.b	(a1)+,d0
		lsl.w	#8,d0
		move.b	(a1)+,d0
		add.w	a3,d0
		eori.w	#$1800,d0	; toggle flip-x/y in VDP
		move.w	d0,(a2)+
		move.b	(a1)+,d0	; calculate flipped x
		ext.w	d0
		neg.w	d0
		add.b	d4,d4
		andi.w	#$18,d4
		addq.w	#8,d4
		sub.w	d4,d0
		add.w	d3,d0
		andi.w	#$1FF,d0
		bne.s	.writeX
		addq.w	#1,d0

	.writeX:
		move.w	d0,(a2)+	; write to buffer
		dbf	d1,BuildSpr_FlipXY	; process next sprite piece

	.return:
		rts

; ---- begin _incObj/sub ChkObjectVisible.asm
; ---------------------------------------------------------------------------
; Subroutine to check if an object is off screen

; output:
;	d0 = flag set if object is off screen
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scronchk:	; disasm: ChkObjectVisible
		move.w	xposi(a0),d0	; get object x-position
		sub.w	(scra_h_posit).w,d0 ; subtract screen x-position
		bmi.s	.offscreen
		cmpi.w	#320,d0		; is object on the screen?
		bge.s	.offscreen	; if not, branch

		move.w	yposi(a0),d1	; get object y-position
		sub.w	(scra_v_posit).w,d1 ; subtract screen y-position
		bmi.s	.offscreen
		cmpi.w	#224,d1		; is object on the screen?
		bge.s	.offscreen	; if not, branch

		moveq	#0,d0		; set flag to 0
		rts

.offscreen:
		moveq	#1,d0		; set flag to 1
		rts
; End of function ChkObjectVisible

; ---------------------------------------------------------------------------
; Subroutine to check if an object is off screen
; More precise than above subroutine, taking width into account

; output:
;	d0 = flag set if object is off screen
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scronchk2:	; disasm: ChkPartiallyVisible
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		move.w	xposi(a0),d0	; get object x-position
		sub.w	(scra_h_posit).w,d0 ; subtract screen x-position
		add.w	d1,d0		; add object width
		bmi.s	.offscreen2
		add.w	d1,d1
		sub.w	d1,d0
		cmpi.w	#320,d0
		bge.s	.offscreen2

		move.w	yposi(a0),d1
		sub.w	(scra_v_posit).w,d1
		bmi.s	.offscreen2
		cmpi.w	#224,d1
		bge.s	.offscreen2

		moveq	#0,d0
		rts

.offscreen2:
		moveq	#1,d0
		rts
; End of function ChkPartiallyVisible

; ---- end _incObj/sub ChkObjectVisible.asm
