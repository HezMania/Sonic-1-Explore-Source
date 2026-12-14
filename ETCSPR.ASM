; ===========================================================================
; ETCSPR.ASM
; Original file date 1991-04-16, ROM range 011718-011BCF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/5C Pylon.asm
; ---------------------------------------------------------------------------
; Object 5C - metal pylons in foreground (SLZ)
; ---------------------------------------------------------------------------

hashira:	; disasm: Pylon
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Pyl_Index(pc,d0.w),d1
		jmp	Pyl_Index(pc,d1.w)
; ===========================================================================
Pyl_Index:	dc.w Pyl_Main-Pyl_Index
		dc.w Pyl_Display-Pyl_Index
; ===========================================================================

Pyl_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Pylon,patbase(a0)
		move.w	#make_art_tile(ArtTile_SLZ_Pylon,0,1),sproffset(a0)
		move.b	#$10,sprhsize(a0)

Pyl_Display:	; Routine 2
		move.l	(scra_h_posit).w,d1
		add.l	d1,d1
		swap	d1
		neg.w	d1
		move.w	d1,xposi(a0)
		move.l	(scra_v_posit).w,d1
		add.l	d1,d1
		swap	d1
		andi.w	#$3F,d1
		neg.w	d1
		addi.w	#$100,d1
		move.w	d1,vposi(a0)
		bra.w	actionsub

; ---- end _incObj/5C Pylon.asm
Map_Pylon:	include	"_maps/Pylon.asm"

; ---- begin _incObj/1B Water Surface.asm
; ---------------------------------------------------------------------------
; Object 1B - water surface (LZ)
; ---------------------------------------------------------------------------

water:	; disasm: WaterSurface
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Surf_Index(pc,d0.w),d1
		jmp	Surf_Index(pc,d1.w)
; ===========================================================================
Surf_Index:	dc.w Surf_Main-Surf_Index
		dc.w Surf_Action-Surf_Index

surf_origX = objoff_30		; original x-axis position
surf_freeze = objoff_32		; flag to freeze animation
; ===========================================================================

Surf_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Surf,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Water_Surface,2,1),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$80,sprhsize(a0)
		move.w	xposi(a0),surf_origX(a0)

Surf_Action:	; Routine 2
		move.w	(scra_h_posit).w,d1
		andi.w	#$FFE0,d1
		add.w	surf_origX(a0),d1
		btst	#0,(v_framebyte).w
		beq.s	.even		; branch on even frames
		addi.w	#$20,d1

.even:
		move.w	d1,xposi(a0)	; match obj x-position to screen position
		move.w	(waterposi).w,d1
		move.w	d1,yposi(a0)	; match obj y-position to water height
		tst.b	surf_freeze(a0)
		bne.s	.stopped
		btst	#bitStart,(v_jpadpress1).w ; is Start button pressed?
		beq.s	.animate	; if not, branch
		addq.b	#3,patno(a0)	; use different frames
		move.b	#1,surf_freeze(a0) ; stop animation
		bra.s	.display
; ===========================================================================

.stopped:
		tst.w	(pauseflag).w	; is the game paused?
		bne.s	.display	; if yes, branch
		move.b	#0,surf_freeze(a0) ; resume animation
		subq.b	#3,patno(a0)	; use normal frames

.animate:
		subq.b	#1,pattim(a0)
		bpl.s	.display
		move.b	#7,pattim(a0)
		addq.b	#1,patno(a0)
		cmpi.b	#3,patno(a0)
		blo.s	.display
		move.b	#0,patno(a0)

.display:
		bra.w	actionsub

; ---- end _incObj/1B Water Surface.asm
Map_Surf:	include	"_maps/Water Surface.asm"
; ---- begin _incObj/0B Pole that Breaks.asm
; ---------------------------------------------------------------------------
; Object 0B - pole that breaks (LZ)
; ---------------------------------------------------------------------------

bou:	; disasm: Pole
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Pole_Index(pc,d0.w),d1
		jmp	Pole_Index(pc,d1.w)
; ===========================================================================
Pole_Index:	dc.w Pole_Main-Pole_Index
		dc.w Pole_Action-Pole_Index
		dc.w Pole_Display-Pole_Index

pole_time = objoff_30		; time between grabbing the pole & breaking
pole_grabbed = objoff_32		; flag set when Sonic grabs the pole
; ===========================================================================

Pole_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#boupat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Pole,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#8,sprhsize(a0)
		move.b	#4,sprpri(a0)
		move.b	#$E1,colino(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; get object type
		mulu.w	#60,d0		; multiply by 60 (1 second)
		move.w	d0,pole_time(a0) ; set breakage time

Pole_Action:	; Routine 2
		tst.b	pole_grabbed(a0) ; has pole already been grabbed?
		beq.s	.grab		; if not, branch
		tst.w	pole_time(a0)
		beq.s	.moveup
		subq.w	#1,pole_time(a0) ; decrement time until break
		bne.s	.moveup
		move.b	#1,patno(a0)	; break the pole
		bra.s	.release
; ===========================================================================

.moveup:
		lea	(v_player).w,a1
		move.w	yposi(a0),d0
		subi.w	#$18,d0
		btst	#bitUp,(swdata1).w ; is "up" pressed?
		beq.s	.movedown	; if not, branch
		subq.w	#1,yposi(a1)	; move Sonic up
		cmp.w	yposi(a1),d0
		blo.s	.movedown
		move.w	d0,yposi(a1)

.movedown:
		addi.w	#$24,d0
		btst	#bitDn,(swdata1).w ; is "down" pressed?
		beq.s	.letgo		; if not, branch
		addq.w	#1,yposi(a1)	; move Sonic down
		cmp.w	yposi(a1),d0
		bhs.s	.letgo
		move.w	d0,yposi(a1)

.letgo:
		move.b	(v_jpadpress2).w,d0
		andi.w	#btnABC,d0	; is A/B/C pressed?
		beq.s	Pole_Display	; if not, branch

.release:
		clr.b	colino(a0)
		addq.b	#2,r_no0(a0) ; goto Pole_Display next
		clr.b	(playerflag).w
		clr.b	(waterstop).w
		clr.b	pole_grabbed(a0)
		bra.s	Pole_Display
; ===========================================================================

.grab:
		tst.b	colicnt(a0)	; has Sonic touched the pole?
		beq.s	Pole_Display	; if not, branch
		lea	(v_player).w,a1
		move.w	xposi(a0),d0
		addi.w	#$14,d0
		cmp.w	xposi(a1),d0
		bhs.s	Pole_Display
		clr.b	colicnt(a0)
		cmpi.b	#4,r_no0(a1)
		bhs.s	Pole_Display
		clr.w	xspeed(a1)	; stop Sonic moving
		clr.w	yspeed(a1)	; stop Sonic moving
		move.w	xposi(a0),d0
		addi.w	#$14,d0
		move.w	d0,xposi(a1)
		bclr	#0,cddat(a1)
		move.b	#id_Hang,mstno(a1) ; set Sonic's animation to "hanging" ($11)
		move.b	#1,(playerflag).w ; lock controls
		move.b	#1,(waterstop).w ; disable wind tunnel
		move.b	#1,pole_grabbed(a0) ; begin countdown to breakage

Pole_Display:	; Routine 4
		bra.w	frameoutchk

; ---- end _incObj/0B Pole that Breaks.asm
boupat:	include	"_maps/Pole that Breaks.asm"	; disasm: Map_Pole
; ---- begin _incObj/0C Flapping Door.asm
; ---------------------------------------------------------------------------
; Object 0C - flapping door (LZ)
; ---------------------------------------------------------------------------

ben:	; disasm: FlapDoor
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Flap_Index(pc,d0.w),d1
		jmp	Flap_Index(pc,d1.w)
; ===========================================================================
Flap_Index:	dc.w Flap_Main-Flap_Index
		dc.w Flap_OpenClose-Flap_Index

flap_time = objoff_32		; time between opening/closing
flap_wait = objoff_30		; time until change
; ===========================================================================

Flap_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#benpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Flapping_Door,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$28,sprhsize(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; get object type
		mulu.w	#60,d0		; multiply by 60 (1 second)
		move.w	d0,flap_time(a0) ; set flap delay time

Flap_OpenClose:	; Routine 2
		subq.w	#1,flap_wait(a0) ; decrement time delay
		bpl.s	.wait		; if time remains, branch
		move.w	flap_time(a0),flap_wait(a0) ; reset time delay
		bchg	#0,mstno(a0)	; open/close door
		tst.b	actflg(a0)
		bpl.s	.nosound
		move.w	#sfx_Door,d0
		jsr	(soundset).l	; play door sound

.wait:
.nosound:
		lea	(Ani_Flap).l,a1
		bsr.w	patchg
		clr.b	(waterstop).w ; enable wind tunnel
		tst.b	patno(a0)	; is the door open?
		bne.s	.display	; if yes, branch
		move.w	(v_player+xposi).w,d0
		cmp.w	xposi(a0),d0	; has Sonic passed through the door?
		bhs.s	.display	; if yes, branch
		move.b	#1,(waterstop).w ; disable wind tunnel
		move.w	#$13,d1
		move.w	#$20,d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub	; make the door solid

.display:
		bra.w	frameoutchk

; ---- end _incObj/0C Flapping Door.asm
		include	"_anim/Flapping Door.asm"
benpat:	include	"_maps/Flapping Door.asm"	; disasm: Map_Flap

; ---- begin _incObj/71 Invisible Barriers.asm
; ---------------------------------------------------------------------------
; Object 71 - invisible solid barriers
; ---------------------------------------------------------------------------

scoli:	; disasm: Invisibarrier
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Invis_Index(pc,d0.w),d1
		jmp	Invis_Index(pc,d1.w)
; ===========================================================================
Invis_Index:	dc.w Invis_Main-Invis_Index
		dc.w Invis_Solid-Invis_Index
; ===========================================================================

Invis_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#scolipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Monitor,0,1),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	userflag(a0),d0 ; get object type
		move.b	d0,d1
		andi.w	#$F0,d0		; read only the 1st byte
		addi.w	#$10,d0
		lsr.w	#1,d0
		move.b	d0,sprhsize(a0)	; set object width
		andi.w	#$F,d1		; read only the 2nd byte
		addq.w	#1,d1
		lsl.w	#3,d1
		move.b	d1,sprvs(a0) ; set object height

Invis_Solid:	; Routine 2
		bsr.w	scronchk
		bne.s	.chkdel
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		moveq	#0,d2
		move.b	sprvs(a0),d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub2

.chkdel:
		out_of_range.s	.delete
		tst.w	(editmode).w	; are you using debug mode?
		beq.s	.nodisplay	; if not, branch
		jmp	(actionsub).l	; if yes, display the object

.nodisplay:
		rts

.delete:
	if CB_SBZBarriers
; Converted monitors have a respawn bit. Ordinary scoli objects do not.
		tst.b	cdsts(a0)
		beq.s	.deleteNow
		jmp	(frameoutchk).l
.deleteNow:
	endif
		jmp	(frameout).l

; ---- end _incObj/71 Invisible Barriers.asm
scolipat:	include	"_maps/Invisible Barriers.asm"	; disasm: Map_Invis
