; ===========================================================================
; DATA.ASM
; ROM range 01E272-0628BF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

		; Nem_SegaLogo has a bunch of padding before it that differs between revisions:
		; - in rev00, it starts at $1DC00, which amounts to $EE bytes
		; - in rev01/rev02, it starts at $1E700, which amounts to $48E bytes
		; From a technical standpoint, this padding serves no purpose.
	if PaddingOptimization=0
		; Spend the existing gap first. Keep the art fixed while it fits.
		if Revision=0
			if * < $1DC00
				org	$1DC00
			endif
		else
			if * < $1E700
				org	$1E700
			endif
		endif
	endif

	if Revision=0
logocg:	binclude	"artnem/Sega Logo.nem"	; large Sega logo [disasm: Nem_SegaLogo]
		even
logomap:	binclude	"tilemaps/Sega Logo.eni" ; large Sega logo (mappings) [disasm: Eni_SegaLogo]
		even
	else
logocg:	binclude	"artnem/Sega Logo (JP1).nem" ; large Sega logo [disasm: Nem_SegaLogo]
		even
logomap:	binclude	"tilemaps/Sega Logo (JP1).eni" ; large Sega logo (mappings) [disasm: Eni_SegaLogo]
		even
	endif

titlemap:	binclude	"tilemaps/Title Screen.eni" ; title screen foreground (mappings) [disasm: Eni_Title]
		even
titlecg:	binclude	"artnem/Title Screen Foreground.nem"	; disasm: Nem_TitleFg
		even
titlesp:	binclude	"artnem/Title Screen Sonic.nem"	; disasm: Nem_TitleSonic
		even
tmcg:	binclude	"artnem/Title Screen TM.nem"	; disasm: Nem_TitleTM
		even
tonderumap:	binclude	"tilemaps/Hidden Japanese Credits.eni" ; Japanese credits (mappings) [disasm: Eni_JapNames]
		even
tonderucg:	binclude	"artnem/Hidden Japanese Credits.nem"	; disasm: Nem_JapNames
		even

; ---------------------------------------------------------------------------
; Uncompressed graphics - Sonic
; ---------------------------------------------------------------------------
playpat:	include	"_maps/Sonic.asm"	; disasm: Map_Sonic

playwrtpat:	include	"_maps/Sonic - Dynamic Gfx Script.asm"	; disasm: SonicDynPLC

playcg:	binclude	"artunc/Sonic.bin"	; Sonic [disasm: Art_Sonic]
		even

; ---------------------------------------------------------------------------
; Compressed graphics - various
; ---------------------------------------------------------------------------
	if Revision=0
kemuricg:	binclude	"artnem/Unused - Smoke.nem"	; disasm: Nem_Smoke (REV00 only; original name from GAME.ASM:1505-1515 stand-ins)
		even
kiraricg:	binclude	"artnem/Unused - SYZ Sparkles.nem"	; disasm: Nem_SyzSparkle (REV00 only; original name from GAME.ASM:1505-1515 stand-ins)
		even
	endif

bariacg:	binclude	"artnem/Shield.nem"	; disasm: Nem_Shield
		even
mutekicg:	binclude	"artnem/Invincibility Stars.nem"	; disasm: Nem_Stars
		even

	if Revision=0
mogakicg:	binclude	"artnem/Unused - LZ Sonic.nem" ; Sonic holding his breath [disasm: Nem_LzSonic]
		even
diefirecg:	binclude	"artnem/Unused - Fireball.nem" ; unused fireball [disasm: Nem_UnkFire]
		even
backtocg:	binclude	"artnem/Unused - SStage Flash.nem" ; entry to special stage flash [disasm: Nem_Warp]
		even
	endif
	if (Revision=0)|CB_Goggles
akuacg:	binclude	"artnem/Unused - Goggles.nem" ; unused goggles [disasm: Nem_Goggle]
		even
	endif

; ---------------------------------------------------------------------------
; Compressed graphics - special stage
; ---------------------------------------------------------------------------
metpat:	include	"_maps/SS Walls.asm"	; disasm: Map_SSWalls

metalcg:	binclude	"artnem/Special Walls.nem" ; special stage walls [disasm: Nem_SSWalls]
		even
tilemap:	binclude	"tilemaps/SS Background 1.eni" ; special stage background (mappings) [disasm: Eni_SSBg1]
		even
tilecg:	binclude	"artnem/Special Birds & Fish.nem" ; special stage birds and fish background [disasm: Nem_SSBgFish]
		even
spawamap:	binclude	"tilemaps/SS Background 2.eni" ; special stage background (mappings) [disasm: Eni_SSBg2]
		even
spawacg:	binclude	"artnem/Special Clouds.nem" ; special stage clouds background [disasm: Nem_SSBgCloud]
		even
spgolecg:	binclude	"artnem/Special GOAL.nem" ; special stage GOAL block [disasm: Nem_SSGOAL]
		even
sprevcg:	binclude	"artnem/Special R.nem"	; special stage R block [disasm: Nem_SSRBlock]
		even
sp1upcg:	binclude	"artnem/Special 1UP.nem" ; special stage 1UP block [disasm: Nem_SS1UpBlock]
		even
spefeccg:	binclude	"artnem/Special Emerald Twinkle.nem" ; special stage stars from a collected emerald [disasm: Nem_SSEmStars]
		even
sphashcg:	binclude	"artnem/Special Red-White.nem" ; special stage red/white block [disasm: Nem_SSRedWhite]
		even
spzon1cg:	binclude	"artnem/Special ZONE1.nem" ; special stage ZONE1 block [disasm: Nem_SSZone1]
		even
spzon2cg:	binclude	"artnem/Special ZONE2.nem" ; ZONE2 block [disasm: Nem_SSZone2]
		even
spzon3cg:	binclude	"artnem/Special ZONE3.nem" ; ZONE3 block [disasm: Nem_SSZone3]
		even
spzon4cg:	binclude	"artnem/Special ZONE4.nem" ; ZONE4 block [disasm: Nem_SSZone4]
		even
spzon5cg:	binclude	"artnem/Special ZONE5.nem" ; ZONE5 block [disasm: Nem_SSZone5]
		even
spzon6cg:	binclude	"artnem/Special ZONE6.nem" ; ZONE6 block [disasm: Nem_SSZone6]
		even
spupcg:	binclude	"artnem/Special UP-DOWN.nem" ; special stage UP/DOWN block [disasm: Nem_SSUpDown]
		even
sphouscg:	binclude	"artnem/Special Emeralds.nem" ; special stage chaos emeralds [disasm: Nem_SSEmerald]
		even
derucg:	binclude	"artnem/Special Ghost.nem" ; special stage ghost block [disasm: Nem_SSGhost]
		even
warpcg:	binclude	"artnem/Special W.nem"	; special stage W block [disasm: Nem_SSWBlock]
		even
breakcg:	binclude	"artnem/Special Glass.nem" ; special stage destroyable glass block [disasm: Nem_SSGlass]
		even
chaoscg:	binclude	"artnem/Special Result Emeralds.nem" ; chaos emeralds on special stage results screen [disasm: Nem_ResultEm]
		even

; ---------------------------------------------------------------------------
; Compressed graphics - GHZ stuff
; ---------------------------------------------------------------------------
greencg:	binclude	"artnem/GHZ Flower Stalk.nem"	; disasm: Nem_Stalk
		even
burankocg:	binclude	"artnem/GHZ Swinging Platform.nem"	; disasm: Nem_Swing
		even
hashicg:	binclude	"artnem/GHZ Bridge.nem"	; disasm: Nem_Bridge
		even
movecg:binclude	"artnem/Unused - GHZ Block.nem"	; disasm: Nem_GhzUnkBlock
		even
tamacg:	binclude	"artnem/GHZ Giant Ball.nem"	; disasm: Nem_Ball
		even
togecg:	binclude	"artnem/Spikes.nem"	; disasm: Nem_Spikes
		even
togehcg:	binclude	"artnem/Unused - GHZ Log.nem"	; disasm: Nem_GhzLog
		even
togehcg2:	binclude	"artnem/GHZ Spiked Log.nem"	; disasm: Nem_SpikePole
		even
jyamacg:	binclude	"artnem/GHZ Purple Rock.nem"	; disasm: Nem_PplRock
		even
brkabecg:	binclude	"artnem/GHZ Breakable Wall.nem"	; disasm: Nem_GhzWall1
		even
kagebcg:	binclude	"artnem/GHZ Edge Wall.nem"	; disasm: Nem_GhzWall2
		even

; ---------------------------------------------------------------------------
; Compressed graphics - LZ stuff
; ---------------------------------------------------------------------------
suimencg:	binclude	"artnem/LZ Water Surface.nem"	; disasm: Nem_Water
		even
mizucg:	binclude	"artnem/LZ Water & Splashes.nem"	; disasm: Nem_Splash
		even
tetsukyucg:binclude	"artnem/LZ Spiked Ball & Chain.nem"	; disasm: Nem_LzSpikeBall
		even
bencg:	binclude	"artnem/LZ Flapping Door.nem"	; disasm: Nem_FlapDoor
		even
awacg:	binclude	"artnem/LZ Bubbles & Countdown.nem"	; disasm: Nem_Bubbles
		even
ugokudaicg:	binclude	"artnem/LZ 32x16 Block.nem"	; disasm: Nem_LzBlock3
		even
tobiracg:	binclude	"artnem/LZ Vertical Door.nem"	; disasm: Nem_LzDoor1
		even
yacg:	binclude	"artnem/LZ Harpoon.nem"	; disasm: Nem_Harpoon
		even
boucg:	binclude	"artnem/LZ Breakable Pole.nem"	; disasm: Nem_LzPole
		even
yukabcg:	binclude	"artnem/LZ Horizontal Door.nem"	; disasm: Nem_LzDoor2
		even
kassyacg:	binclude	"artnem/LZ Wheel.nem"	; disasm: Nem_LzWheel
		even
kazaricg:	binclude	"artnem/LZ Gargoyle & Fireball.nem"	; disasm: Nem_Gargoyle
		even
sekichyucg:	binclude	"artnem/LZ Blocks.nem"	; disasm: Nem_LzBlock2
		even
ukabuiwacg:	binclude	"artnem/LZ Rising Platform.nem"	; disasm: Nem_LzPlatfm
		even
ukuishicg:	binclude	"artnem/LZ Cork.nem"	; disasm: Nem_Cork
		even
iwacg:	binclude	"artnem/LZ 32x32 Block.nem"	; disasm: Nem_LzBlock1
		even

; ---------------------------------------------------------------------------
; Compressed graphics - MZ stuff
; ---------------------------------------------------------------------------
fecg:	binclude	"artnem/MZ Metal Blocks.nem"	; disasm: Nem_MzMetal
		even
swichcg:	binclude	"artnem/MZ Switch.nem"	; disasm: Nem_MzSwitch
		even
ochicg:	binclude	"artnem/MZ Green Glass Block.nem"	; disasm: Nem_MzGlass
		even
kusacg:	binclude	"artnem/Unused - Grass.nem"	; disasm: Nem_UnkGrass
		even
firecg:	binclude	"artnem/Fireballs.nem"	; disasm: Nem_MzFire
		even
yogancg:	binclude	"artnem/MZ Lava.nem"	; disasm: Nem_Lava
		even
blockcg:	binclude	"artnem/MZ Green Pushable Block.nem"	; disasm: Nem_MzBlock
		even
Nem_MzUnkBlock:	binclude	"artnem/Unused - MZ Background.nem"
		even

; ---------------------------------------------------------------------------
; Compressed graphics - SLZ stuff
; ---------------------------------------------------------------------------
sisoocg:	binclude	"artnem/SLZ Seesaw.nem"	; disasm: Nem_Seesaw
		even
sballcg:	binclude	"artnem/SLZ Little Spikeball.nem"	; disasm: Nem_SlzSpike
		even
senpukicg:	binclude	"artnem/SLZ Fan.nem"	; disasm: Nem_Fan
		even
kowarecg:	binclude	"artnem/SLZ Breakable Wall.nem"	; disasm: Nem_SlzWall
		even
hashiracg:	binclude	"artnem/SLZ Pylon.nem"	; disasm: Nem_Pylon
		even
burancocg:	binclude	"artnem/SLZ Swinging Platform.nem"	; disasm: Nem_SlzSwing
		even
break4:	binclude	"artnem/SLZ 32x32 Block.nem"	; disasm: Nem_SlzBlock
		even
hassyacg:	binclude	"artnem/SLZ Cannon.nem"	; disasm: Nem_SlzCannon
		even

; ---------------------------------------------------------------------------
; Compressed graphics - SYZ stuff
; ---------------------------------------------------------------------------
bobincg:	binclude	"artnem/SYZ Bumper.nem"	; disasm: Nem_Bumper
		even
tekyucg:	binclude	"artnem/SYZ Small Spikeball.nem"	; disasm: Nem_SyzSpike2
		even
switchcg:	binclude	"artnem/Switch.nem"	; disasm: Nem_LzSwitch
		even
fetamacg:	binclude	"artnem/SYZ Large Spikeball.nem"	; disasm: Nem_SyzSpike1
		even

; ---------------------------------------------------------------------------
; Compressed graphics - SBZ stuff
; ---------------------------------------------------------------------------
rkagecg:	binclude	"artnem/SBZ Running Disc.nem"	; disasm: Nem_SbzWheel1
		even
mawaricg:	binclude	"artnem/SBZ Junction Wheel.nem"	; disasm: Nem_SbzWheel2
		even
nokocg:	binclude	"artnem/SBZ Pizza Cutter.nem"	; disasm: Nem_Cutter
		even
spcg:	binclude	"artnem/SBZ Stomper.nem"	; disasm: Nem_Stomper
		even
yukafcg:	binclude	"artnem/SBZ Spinning Platform.nem"	; disasm: Nem_SpinPform
		even
pyukacg:	binclude	"artnem/SBZ Trapdoor.nem"	; disasm: Nem_TrapDoor
		even
dai6cg:	binclude	"artnem/SBZ Collapsing Floor.nem"	; disasm: Nem_SbzFloor
		even
elecg:	binclude	"artnem/SBZ Electrocuter.nem"	; disasm: Nem_Electric
		even
yukaecg:	binclude	"artnem/SBZ Vanishing Block.nem"	; disasm: Nem_SbzBlock
		even
fire6cg:	binclude	"artnem/SBZ Flaming Pipe.nem"	; disasm: Nem_FlamePipe
		even
door6cg:	binclude	"artnem/SBZ Small Vertical Door.nem"	; disasm: Nem_SbzDoor1
		even
yukagcg:	binclude	"artnem/SBZ Sliding Floor Trap.nem"	; disasm: Nem_SlideFloor
		even
yukahcg:	binclude	"artnem/SBZ Large Horizontal Door.nem"	; disasm: Nem_SbzDoor2
		even
yukaicg:	binclude	"artnem/SBZ Crushing Girder.nem"	; disasm: Nem_Girder
		even

; ---------------------------------------------------------------------------
; Compressed graphics - enemies
; ---------------------------------------------------------------------------
butacg:	binclude	"artnem/Enemy Ball Hog.nem"	; disasm: Nem_BallHog
		even
kanicg:	binclude	"artnem/Enemy Crabmeat.nem"	; disasm: Nem_Crabmeat
		even
hachicg:	binclude	"artnem/Enemy Buzz Bomber.nem"	; disasm: Nem_Buzz
		even
bakuhacg:	binclude	"artnem/Unused - Explosion.nem"	; disasm: Nem_UnkExplode
		even
moguracg:	binclude	"artnem/Enemy Burrobot.nem"	; disasm: Nem_Burrobot
		even
fishcg:	binclude	"artnem/Enemy Chopper.nem"	; disasm: Nem_Chopper
		even
fish2cg:	binclude	"artnem/Enemy Jaws.nem"	; disasm: Nem_Jaws
		even
arumacg:	binclude	"artnem/Enemy Roller.nem"	; disasm: Nem_Roller
		even
musicg:	binclude	"artnem/Enemy Motobug.nem"	; disasm: Nem_Motobug
		even
kamerecg:	binclude	"artnem/Enemy Newtron.nem"	; disasm: Nem_Newtron
		even
yadocg:	binclude	"artnem/Enemy Yadrin.nem"	; disasm: Nem_Yadrin
		even
batcg:	binclude	"artnem/Enemy Basaran.nem"	; disasm: Nem_Basaran
		even
usacg:	binclude	"artnem/Enemy Splats.nem"	; disasm: Nem_Splats
		even
brobocg:	binclude	"artnem/Enemy Bomb.nem"	; disasm: Nem_Bomb
		even
unicg:	binclude	"artnem/Enemy Orbinaut.nem"	; disasm: Nem_Orbinaut
		even
imocg:	binclude	"artnem/Enemy Caterkiller.nem"	; disasm: Nem_Cater
		even

; ---------------------------------------------------------------------------
; Compressed graphics - various
; ---------------------------------------------------------------------------
zonecg:	binclude	"artnem/Title Cards.nem"	; disasm: Nem_TitleCard
		even
scorecg:	binclude	"artnem/HUD.nem"	; HUD (rings, time, score) [disasm: Nem_Hud]
		even
playnocg:	binclude	"artnem/HUD - Life Counter Icon.nem"	; disasm: Nem_Lives
		even
ringcg:	binclude	"artnem/Rings.nem"	; disasm: Nem_Ring
		even
itemcg:	binclude	"artnem/Monitors.nem"	; disasm: Nem_Monitors
		even
yararecg:	binclude	"artnem/Explosion.nem"	; disasm: Nem_Explode
		even
tencg:	binclude	"artnem/Points.nem"	; points from destroyed enemy or object [disasm: Nem_Points]
		even
overcg:	binclude	"artnem/Game Over.nem"	; game over / time over [disasm: Nem_GameOver]
		even
jumpcg:	binclude	"artnem/Spring Horizontal.nem"	; disasm: Nem_HSpring
		even
jump2cg:	binclude	"artnem/Spring Vertical.nem"	; disasm: Nem_VSpring
		even
golecg:	binclude	"artnem/Signpost.nem"	; end of level signpost [disasm: Nem_SignPost]
		even
savecg:	binclude	"artnem/Lamppost.nem"	; disasm: Nem_Lamp
		even
ebigringcg:	binclude	"artnem/Giant Ring Flash.nem"	; disasm: Nem_BigFlash
		even
btencg:	binclude	"artnem/Hidden Bonuses.nem" ; hidden bonuses at end of a level [disasm: Nem_Bonus]
		even

; ---------------------------------------------------------------------------
; Compressed graphics - continue screen
; ---------------------------------------------------------------------------
contcg:	binclude	"artnem/Continue Screen Sonic.nem"	; disasm: Nem_ContSonic
		even
sdsoniccg:	binclude	"artnem/Continue Screen Stuff.nem"	; disasm: Nem_MiniSonic
		even

; ---------------------------------------------------------------------------
; Compressed graphics - animals
; ---------------------------------------------------------------------------
usagicg:	binclude	"artnem/Animal Rabbit.nem"	; disasm: Nem_Rabbit
		even
niwacg:	binclude	"artnem/Animal Chicken.nem"	; disasm: Nem_Chicken
		even
pengcg:	binclude	"artnem/Animal Penguin.nem"	; disasm: Nem_Penguin
		even
azarcg:	binclude	"artnem/Animal Seal.nem"	; disasm: Nem_Seal
		even
fbutacg:	binclude	"artnem/Animal Pig.nem"	; disasm: Nem_Pig
		even
fliccg:	binclude	"artnem/Animal Flicky.nem"	; disasm: Nem_Flicky
		even
risucg:	binclude	"artnem/Animal Squirrel.nem"	; disasm: Nem_Squirrel
		even

; ---------------------------------------------------------------------------
; Compressed graphics - primary patterns and block mappings
; ---------------------------------------------------------------------------
zone1blk:	binclude	"map16/GHZ.eni"	; disasm: Blk16_GHZ
		even
enkeicg:	binclude	"artnem/8x8 - GHZ1.nem"	; GHZ primary patterns [disasm: Nem_GHZ_1st]
		even
zone1cg:	binclude	"artnem/8x8 - GHZ2.nem"	; GHZ secondary patterns [disasm: Nem_GHZ_2nd]
		even
zone1map:	binclude	"map256/GHZ.kos"	; disasm: Blk256_GHZ
		even

zone2blk:	binclude	"map16/LZ.eni"	; disasm: Blk16_LZ
		even
zone2cg:		binclude	"artnem/8x8 - LZ.nem"	; LZ primary patterns [disasm: Nem_LZ]
		even
zone2map:	binclude	"map256/LZ.kos"	; disasm: Blk256_LZ
		even

zone3blk:	binclude	"map16/MZ.eni"	; disasm: Blk16_MZ
		even
zone3cg:		binclude	"artnem/8x8 - MZ.nem"	; MZ primary patterns [disasm: Nem_MZ]
		even
zone3map:	; disasm: Blk256_MZ
	if Revision=0
		binclude	"map256/MZ.kos"
		even
	else
		binclude	"map256/MZ (JP1).kos"
		even
	endif

zone4blk:	binclude	"map16/SLZ.eni"	; disasm: Blk16_SLZ
		even
zone4cg:	binclude	"artnem/8x8 - SLZ.nem"	; SLZ primary patterns [disasm: Nem_SLZ]
		even
zone4map:	binclude	"map256/SLZ.kos"	; disasm: Blk256_SLZ
		even

zone5blk:	binclude	"map16/SYZ.eni"	; disasm: Blk16_SYZ
		even
zone5cg:	binclude	"artnem/8x8 - SYZ.nem"	; SYZ primary patterns [disasm: Nem_SYZ]
		even
zone5map:	binclude	"map256/SYZ.kos"	; disasm: Blk256_SYZ
		even

zone6blk:	binclude	"map16/SBZ.eni"	; disasm: Blk16_SBZ
		even
zone6cg:	binclude	"artnem/8x8 - SBZ.nem"	; SBZ primary patterns [disasm: Nem_SBZ]
		even
zone6map:	; disasm: Blk256_SBZ
	if Revision=0
		binclude	"map256/SBZ.kos"
		even
	else
		binclude	"map256/SBZ (JP1).kos"
		even
	endif

; ---------------------------------------------------------------------------
; Compressed graphics - bosses and ending sequence
; ---------------------------------------------------------------------------
boss1cg:	binclude	"artnem/Boss - Main.nem"	; disasm: Nem_Eggman
		even
boss2cg:	binclude	"artnem/Boss - Weapons.nem"	; disasm: Nem_Weapons
		even
masincg:	binclude	"artnem/Prison Capsule.nem"	; disasm: Nem_Prison
		even
boss7cg:	binclude	"artnem/Boss - Eggman in SBZ2 & FZ.nem"	; disasm: Nem_Sbz2Eggman
		even
pistoncg:	binclude	"artnem/Boss - Final Zone.nem"	; disasm: Nem_FzBoss
		even
b7legcg:	binclude	"artnem/Boss - Eggman after FZ Fight.nem"	; disasm: Nem_FzEggman
		even
bfirecg:	binclude	"artnem/Boss - Exhaust Flame.nem"	; disasm: Nem_Exhaust
		even
edchaoscg:	binclude	"artnem/Ending - Emeralds.nem"	; disasm: Nem_EndEm
		even
endplaycg:	binclude	"artnem/Ending - Sonic.nem"	; disasm: Nem_EndSonic
		even
endbosscg:	binclude	"artnem/Ending - Try Again.nem"	; disasm: Nem_TryAgain
		even
	if Revision=0
Nem_EndEggman:
		binclude	"artnem/Unused - Eggman Ending.nem"
		even
	endif
endhanacg:	binclude	"artkos/Flowers at Ending.kos" ; ending sequence animated flowers [disasm: Kos_EndFlowers]
		even
endblkcg:	binclude	"artnem/Ending - Flowers.nem"	; disasm: Nem_EndFlower
		even
staffcg:	binclude	"artnem/Ending - Credits.nem"	; disasm: Nem_CreditText
		even
rogocg:	binclude	"artnem/Ending - StH Logo.nem"	; disasm: Nem_EndStH
		even

