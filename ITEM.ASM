; ===========================================================================
; ITEM.ASM
; Original file date 1991-05-15, ROM range 00A79A-00ACA5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/26 Monitor.asm
; ---------------------------------------------------------------------------
; Object 26 - monitors
; ---------------------------------------------------------------------------

item:	; disasm: Monitor
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Mon_Index(pc,d0.w),d1
		jmp	Mon_Index(pc,d1.w)
; ===========================================================================
Mon_Index:	dc.w Mon_Main-Mon_Index
		dc.w Mon_Solid-Mon_Index
		dc.w Mon_BreakOpen-Mon_Index
		dc.w Mon_Animate-Mon_Index
		dc.w Mon_Display-Mon_Index
; ===========================================================================

Mon_Main:	; Routine 0
	if CB_SBZBarriers
; ZONE6ACT 1093-1371 marks ten remembered $A6 entries as scoli.
; Intercept only these size codes in SBZ2 before any item selection.
		cmpi.w	#(id_SBZ<<8)+1,(stageno).w
		bne.s	.box
		tst.b	cdsts(a0)
		beq.s	.box
		move.b	userflag(a0),d0
		andi.b	#$F9,d0
		cmpi.b	#$11,d0
		bne.s	.box
		move.b	#scoli_act,actno(a0)
		jmp	(scoli).l
.box:
	endif
		addq.b	#2,r_no0(a0)
		move.b	#$E,sprvs(a0)
		move.b	#$E,sprhs(a0)
		move.l	#itempat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Monitor,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$F,sprhsize(a0)
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		bclr	#7,2(a2,d0.w)
		btst	#0,2(a2,d0.w)	; has monitor been broken?
		beq.s	.notbroken	; if not, branch
		move.b	#8,r_no0(a0) ; run "Mon_Display" routine
		move.b	#$B,patno(a0)	; use broken monitor frame
		rts
; ===========================================================================

.notbroken:
		move.b	#$46,colino(a0)
	if CB_TestTerrain&CB_ShortStars
		tst.b	(stageno).w
		bne.s	.ordinary
		tst.b	(cbTestZoneMode).w
		beq.s	.ordinary
		cmpi.b	#5,userflag(a0)
		bne.s	.ordinary
		move.b	#5,mstno(a0)
		bra.w	Mon_Solid
.ordinary:
	endif
	if CB_Aqualung
		; Keep an explicit goggles monitor, even under randomization.
		; Also designate one existing box in each water act for testing.
		cmpi.b	#8,userflag(a0)
		beq.s	.mizu
		cmpi.b	#id_LZ,(stageno).w
		bne.s	.other
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	.boxes(pc,d0.w),d0
		cmp.w	xposi(a0),d0
		bne.s	.other
.mizu:
		move.b	#8,mstno(a0)
		bra.s	Mon_Solid
.boxes:		dc.w	$510,$50,$450,$510
.other:
	endif
	if CB_RandomMonitors
		; Code Book: the original rolled the contents (ITEM.ASM:53-60).
		; Timer 0-5 gives types 1-6, 6 and 7 clamp to 6 (kane, 10 rings).
		move.b	(systemtimer+3).w,d0
		andi.b	#7,d0
		cmpi.b	#6,d0
		bcs.s	.jump2
		move.b	#5,d0
.jump2:
		addq.b	#1,d0
		move.b	d0,mstno(a0)
	else
		move.b	userflag(a0),mstno(a0)
	endif

Mon_Solid:	; Routine 2
		move.b	r_no1(a0),d0 ; is monitor set to fall?
		beq.s	.normal		; if not, branch
		subq.b	#2,d0
		bne.s	.fall

		; 2nd Routine 2
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		bsr.w	ridechk
		btst	#3,cddat(a1) ; is Sonic on top of the monitor?
		bne.w	.ontop		; if yes, branch
		clr.b	r_no1(a0)
		bra.w	Mon_Animate
; ===========================================================================

.ontop:
		move.w	#$10,d3
		move.w	xposi(a0),d2
		bsr.w	rideplayset2
		bra.w	Mon_Animate
; ===========================================================================

.fall:		; 2nd Routine 4
		bsr.w	ObjectFall
		jsr	(emycol_d).l
		tst.w	d1
		bpl.w	Mon_Animate
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		clr.b	r_no1(a0)
		bra.w	Mon_Animate
; ===========================================================================

.normal:	; 2nd Routine 0
		move.w	#$1A,d1
		move.w	#$F,d2
		bsr.w	Mon_SolidSides
		beq.w	loc_A25C
		tst.w	yspeed(a1)
		bmi.s	loc_A20A
		cmpi.b	#id_Roll,mstno(a1) ; is Sonic rolling?
		beq.s	loc_A25C	; if yes, branch

loc_A20A:
		tst.w	d1
		bpl.s	loc_A220
		sub.w	d3,yposi(a1)
		bsr.w	rideonset
		move.b	#2,r_no1(a0)
		bra.w	Mon_Animate
; ===========================================================================

loc_A220:
		tst.w	d0
		beq.w	loc_A246
		bmi.s	loc_A230
		tst.w	xspeed(a1)
		bmi.s	loc_A246
		bra.s	loc_A236
; ===========================================================================

loc_A230:
		tst.w	xspeed(a1)
		bpl.s	loc_A246

loc_A236:
		sub.w	d0,xposi(a1)
		move.w	#0,mspeed(a1)
		move.w	#0,xspeed(a1)

loc_A246:
		btst	#1,cddat(a1)
		bne.s	loc_A26A
		bset	#5,cddat(a1)
		bset	#5,cddat(a0)
		bra.s	Mon_Animate
; ===========================================================================

loc_A25C:
		btst	#5,cddat(a0)
		beq.s	Mon_Animate
		move.w	#1,mstno(a1)	; clear obAnim and set obNextAni to 1

loc_A26A:
		bclr	#5,cddat(a0)
		bclr	#5,cddat(a1)

Mon_Animate:	; Routine 6
		lea	(Ani_Monitor).l,a1
		bsr.w	patchg

Mon_Display:	; Routine 8
		bsr.w	actionsub
		out_of_range.w	frameout
		rts
; ===========================================================================

Mon_BreakOpen:	; Routine 4
		addq.b	#2,r_no0(a0)
		move.b	#0,colino(a0)
		bsr.w	actwkchk
		bne.s	Mon_Explode
		_move.b	#item2_act,actno(a1) ; load monitor contents object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	mstno(a0),mstno(a1)

Mon_Explode:
		bsr.w	actwkchk
		bne.s	.fail
		_move.b	#yarare_act,actno(a1) ; load explosion object
		addq.b	#2,r_no0(a1) ; don't create an animal
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)

.fail:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		bset	#0,2(a2,d0.w)
		move.b	#9,mstno(a0)	; set monitor type to broken
		bra.w	actionsub

; ---- end _incObj/26 Monitor.asm
; ---- begin _incObj/2E Monitor Content Power-Up.asm
; ---------------------------------------------------------------------------
; Object 2E - contents of monitors
; ---------------------------------------------------------------------------

item2:	; disasm: PowerUp
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Pow_Index(pc,d0.w),d1
		jsr	Pow_Index(pc,d1.w)
		bra.w	actionsub
; ===========================================================================
Pow_Index:	dc.w Pow_Main-Pow_Index
		dc.w Pow_Move-Pow_Index
		dc.w Pow_Delete-Pow_Index
; ===========================================================================

Pow_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#make_art_tile(ArtTile_Monitor,0,0),sproffset(a0)
		move.b	#$24,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.w	#-$300,yspeed(a0)
		moveq	#0,d0
		move.b	mstno(a0),d0	; get subtype
		addq.b	#2,d0
		move.b	d0,patno(a0)	; use correct frame
		movea.l	#itempat,a1
		add.b	d0,d0
		adda.w	(a1,d0.w),a1
		addq.w	#1,a1
		move.l	a1,patbase(a0)

Pow_Move:	; Routine 2
		tst.w	yspeed(a0)	; is object moving?
		bpl.w	Pow_Checks	; if not, branch
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)	; reduce object speed
		rts
; ===========================================================================

Pow_Checks:
		addq.b	#2,r_no0(a0)
		move.w	#29,pattim(a0) ; display icon for half a second

Pow_ChkEggman:
		move.b	mstno(a0),d0
		cmpi.b	#1,d0		; does monitor contain Eggman?
		bne.s	Pow_ChkSonic
	if FixBugs
		; Fix the Eggman monitor
		; https://info.sonicretro.org/SCHG_How-to:Have_a_functional_Eggman_monitor_in_Sonic_1
		move.w	xposi(a0),spik_origX(a0)	; needed to display the icon properly
		jmp	(Spik_Hurt).l		; use spikes to hurt Sonic
	else
		rts		; Eggman monitor does nothing
	endif
; ===========================================================================

Pow_ChkSonic:
		cmpi.b	#2,d0		; does monitor contain Sonic?
		bne.s	Pow_ChkShoes

ExtraLife:
		addq.b	#1,(pl_suu).w	; add 1 to the number of lives you have
		addq.b	#1,(pl_suu_f).w ; update the lives counter
		move.w	#bgm_ExtraLife,d0
		jmp	(bgmset).l	; play extra life music
; ===========================================================================

Pow_ChkShoes:
		cmpi.b	#3,d0		; does monitor contain speed shoes?
		bne.s	Pow_ChkShield

		move.b	#1,(plpower_s).w	; speed up the BG music
		move.w	#$4B0,(v_player+speeduptimer).w	; time limit for the power-up
		move.w	#$C00,(plmaxspdwk).w ; change Sonic's top speed
		move.w	#$18,(pladdspdwk).w	; change Sonic's acceleration
		move.w	#$80,(plretspdwk).w	; change Sonic's deceleration
		move.w	#bgm_Speedup,d0
		jmp	(bgmset).l		; Speed up the music
; ===========================================================================

Pow_ChkShield:
		cmpi.b	#4,d0		; does monitor contain a shield?
		bne.s	Pow_ChkInvinc

		move.b	#1,(plpower_b).w	; give Sonic a shield
		move.b	#baria_act,(v_shieldobj).w ; load shield object ($38)
		move.w	#sfx_Shield,d0
		jmp	(bgmset).l	; play shield sound
; ===========================================================================

Pow_ChkInvinc:
		cmpi.b	#5,d0		; does monitor contain invincibility?
		bne.s	Pow_ChkRings

		move.b	#1,(plpower_m).w	; make Sonic invincible
		move.w	#$4B0,(v_player+mutekitimer).w ; time limit for the power-up
		move.b	#baria_act,(v_starsobj1).w ; load stars object ($3801)
		move.b	#1,(v_starsobj1+mstno).w
		move.b	#baria_act,(v_starsobj2).w ; load stars object ($3802)
		move.b	#2,(v_starsobj2+mstno).w
		move.b	#baria_act,(v_starsobj3).w ; load stars object ($3803)
		move.b	#3,(v_starsobj3+mstno).w
		move.b	#baria_act,(v_starsobj4).w ; load stars object ($3804)
		move.b	#4,(v_starsobj4+mstno).w
		tst.b	(bossstart).w ; is boss mode on?
		bne.s	Pow_NoMusic	; if yes, branch
	if Revision<>0
		cmpi.w	#$C,(pl_air).w
		bls.s	Pow_NoMusic
	endif
		move.w	#bgm_Invincible,d0
		jmp	(bgmset).l ; play invincibility music
; ===========================================================================

Pow_NoMusic:
		rts
; ===========================================================================

Pow_ChkRings:
		cmpi.b	#6,d0		; does monitor contain 10 rings?
		bne.s	Pow_ChkS

		addi.w	#10,(plring).w	; add 10 rings to the number of rings you have
		ori.b	#1,(plring_f).w ; update the ring counter
	if CB_FiftyRingLife
		; Code Book: an extra life at 50 rings (ITEM.ASM:274-277), flag bit 0 of plring_f2
		cmpi.w	#50,(plring).w
		blo.s	Pow_RingSound
		bset	#0,(plring_f2).w
		beq.w	ExtraLife
	endif
		cmpi.w	#100,(plring).w ; check if you have 100 rings
		blo.s	Pow_RingSound
		bset	#1,(plring_f2).w
		beq.w	ExtraLife
		cmpi.w	#200,(plring).w ; check if you have 200 rings
		blo.s	Pow_RingSound
		bset	#2,(plring_f2).w
		beq.w	ExtraLife

Pow_RingSound:
		move.w	#sfx_Ring,d0
		jmp	(bgmset).l	; play ring sound
; ===========================================================================

Pow_ChkS:
		cmpi.b	#7,d0		; does monitor contain 'S'?
		bne.s	Pow_ChkGoggles
		nop	

Pow_ChkGoggles:
	if CB_Aqualung
		cmpi.b	#8,d0
		bne.s	Pow_ChkEnd
		move.b	#1,(plpower_a).w
		jsr	(plairset).l	; restore music even during the last 12 seconds
		move.w	#sfx_Bubble,d0
		jmp	(soundset).l
	endif
Pow_ChkEnd:
		rts
; ===========================================================================

Pow_Delete:	; Routine 4
		subq.w	#1,pattim(a0)
		bmi.w	frameout	; delete after half a second
		rts

; ---- end _incObj/2E Monitor Content Power-Up.asm
; ---- begin _incObj/26 Monitor (SolidSides subroutine).asm
; ---------------------------------------------------------------------------
; Subroutine to make the sides of a monitor solid
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Mon_SolidSides:
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.s	loc_A4E6
		move.w	d1,d3
		add.w	d3,d3
		cmp.w	d3,d0
		bhi.s	loc_A4E6
		move.b	sprvs(a1),d3
		ext.w	d3
		add.w	d3,d2
		move.w	yposi(a1),d3
		sub.w	yposi(a0),d3
		add.w	d2,d3
		bmi.s	loc_A4E6
		add.w	d2,d2
		cmp.w	d2,d3
		bhs.s	loc_A4E6
		tst.b	(playerflag).w
		bmi.s	loc_A4E6
		cmpi.b	#6,(v_player+r_no0).w
		bhs.s	loc_A4E6
		tst.w	(editmode).w
		bne.s	loc_A4E6
		cmp.w	d0,d1
		bhs.s	loc_A4DC
		add.w	d1,d1
		sub.w	d1,d0

loc_A4DC:
		cmpi.w	#$10,d3
		blo.s	loc_A4EA

loc_A4E2:
		moveq	#1,d1
		rts
; ===========================================================================

loc_A4E6:
		moveq	#0,d1
		rts
; ===========================================================================

loc_A4EA:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addq.w	#4,d1
		move.w	d1,d2
		add.w	d2,d2
		add.w	xposi(a1),d1
		sub.w	xposi(a0),d1
		bmi.s	loc_A4E2
		cmp.w	d2,d1
		bhs.s	loc_A4E2
		moveq	#-1,d1
		rts
; End of function Mon_SolidSides

; ---- end _incObj/26 Monitor (SolidSides subroutine).asm
		include	"_anim/Monitor.asm"
itempat:	include	"_maps/Monitor.asm"	; disasm: Map_Monitor
