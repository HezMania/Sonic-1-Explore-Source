; ===========================================================================
; TOGE.ASM
; Original file date 1991-04-28, ROM range 00D4B6-00D6DD (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/36 Spikes.asm
; ---------------------------------------------------------------------------
; Object 36 - spikes
; ---------------------------------------------------------------------------

toge:	; disasm: Spikes
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Spik_Index(pc,d0.w),d1
		jmp	Spik_Index(pc,d1.w)
; ===========================================================================
Spik_Index:	dc.w Spik_Main-Spik_Index
		dc.w Spik_Solid-Spik_Index

spik_origX = objoff_30		; start X position
spik_origY = objoff_32		; start Y position

Spik_Var:	dc.b 0,	$14		; frame number, object width
		dc.b 1,	$10
		dc.b 2,	4
		dc.b 3,	$1C
		dc.b 4,	$40
		dc.b 5,	$10
; ===========================================================================

Spik_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#togepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Spikes,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	userflag(a0),d0
		andi.b	#$F,userflag(a0)
		andi.w	#$F0,d0
		lea	(Spik_Var).l,a1
		lsr.w	#3,d0
		adda.w	d0,a1
		move.b	(a1)+,patno(a0)
		move.b	(a1)+,sprhsize(a0)
		move.w	xposi(a0),spik_origX(a0)
		move.w	yposi(a0),spik_origY(a0)

Spik_Solid:	; Routine 2
	if CB_TouchSpikes
; Bit 3 is unused in the shipped movement nibble. Opt in with $08/$18.
		btst	#3,userflag(a0)
		beq.s	.solid
		move.b	#$83,colino(a0)
		tst.b	patno(a0)
		beq.w	Spik_Display
		move.b	#$82,colino(a0)
		bra.w	Spik_Display
.solid:
	endif
		bsr.w	Spik_Type0x	; make the object move
		move.w	#4,d2
		cmpi.b	#5,patno(a0)	; is object type $5x ?
		beq.s	Spik_SideWays	; if yes, branch
		cmpi.b	#1,patno(a0)	; is object type $1x ?
		bne.s	Spik_Upright	; if not, branch
		move.w	#$14,d2

; Spikes types $1x and $5x face sideways

; [TOGE.ASM:60] 横のとげ
;     “Sideways spikes”
Spik_SideWays:
		move.w	#$1B,d1
		move.w	d2,d3
		addq.w	#1,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		btst	#3,cddat(a0)
		bne.s	Spik_Display
		cmpi.w	#1,d4
		beq.s	Spik_Hurt
		bra.s	Spik_Display
; ===========================================================================

; Spikes types $0x, $2x, $3x and $4x face up or down

; [TOGE.ASM:72] 縦のとげ
;     “Upright spikes”
Spik_Upright:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		btst	#3,cddat(a0)
		bne.s	Spik_Hurt
		tst.w	d4
		bpl.s	Spik_Display

; [TOGE.ASM:85] プレイヤーダメージ
;     “Player damage” (tst.b plpower_m *player power muteki)
Spik_Hurt:
		tst.b	(plpower_m).w	; is Sonic invincible?
		bne.s	Spik_Display	; if yes, branch
	if FixBugs
		; (Proper) Spike Bug Fix
		; https://info.sonicretro.org/SCHG_How-to:Change_Spike_behavior_in_Sonic_1
		tst.w	(v_player+nocolitimer).w	; is Sonic invulnerable?
		bne.s	Spik_Display		; if yes, branch
	endif
		move.l	a0,-(sp)
		movea.l	a0,a2
		lea	(v_player).w,a0
		cmpi.b	#4,r_no0(a0)
		bhs.s	loc_CF20

	if Revision<>2|FixBugs
		move.l	yposi(a0),d3
		move.w	yspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
	else
		; --- REVXB ("Revision 2") Spike Bug Fix ---
		; REVXB is a mod of REV01 created for Sonic Mega Collection (2002), and
		; the only change made is this dirty spike bug fix. The above code was
		; relocated to unused vector entries at the start of the ROM (see "loc_E0"). 
		; Consider enabling "FixBugs" for a clean solution (see above).
		tst.w	nocolitimer(a0)	; Is Sonic flashing after being hurt?
		bne.s	loc_CF20	; If so, skip getting hurt
		jmp	(loc_E0).l	; This is a copy of the above code that was pushed aside for this
loc_D5A2:
	endif

		sub.l	d0,d3
		move.l	d3,yposi(a0)
		jsr	(playdamageset).l

loc_CF20:
		movea.l	(sp)+,a0

Spik_Display:
		bsr.w	actionsub
		out_of_range.w	frameout,spik_origX(a0)
		rts
; ===========================================================================

Spik_Type0x:
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	Spik_TypeIndex(pc,d0.w),d1
		jmp	Spik_TypeIndex(pc,d1.w)
; ===========================================================================
Spik_TypeIndex:	dc.w Spik_Type00-Spik_TypeIndex
		dc.w Spik_Type01-Spik_TypeIndex
		dc.w Spik_Type02-Spik_TypeIndex
; ===========================================================================

Spik_Type00:
		rts		; don't move the object
; ===========================================================================

Spik_Type01:
		bsr.w	Spik_Wait
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		add.w	spik_origY(a0),d0
		move.w	d0,yposi(a0)	; move the object vertically
		rts
; ===========================================================================

Spik_Type02:
		bsr.w	Spik_Wait
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		add.w	spik_origX(a0),d0
		move.w	d0,xposi(a0)	; move the object horizontally
		rts
; ===========================================================================

Spik_Wait:
		tst.w	objoff_38(a0)		; is time delay = zero?
		beq.s	loc_CFA4	; if yes, branch
		subq.w	#1,objoff_38(a0)	; subtract 1 from time delay
		bne.s	locret_CFE6
		tst.b	actflg(a0)
		bpl.s	locret_CFE6
		move.w	#sfx_SpikesMove,d0
		jsr	(soundset).l	; play "spikes moving" sound
		bra.s	locret_CFE6
; ===========================================================================

loc_CFA4:
		tst.w	objoff_36(a0)
		beq.s	loc_CFC6
		subi.w	#$800,objoff_34(a0)
		bcc.s	locret_CFE6
		move.w	#0,objoff_34(a0)
		move.w	#0,objoff_36(a0)
		move.w	#60,objoff_38(a0)	; set time delay to 1 second
		bra.s	locret_CFE6
; ===========================================================================

loc_CFC6:
		addi.w	#$800,objoff_34(a0)
		cmpi.w	#$2000,objoff_34(a0)
		blo.s	locret_CFE6
		move.w	#$2000,objoff_34(a0)
		move.w	#1,objoff_36(a0)
		move.w	#60,objoff_38(a0)	; set time delay to 1 second

locret_CFE6:
		rts

; ---- end _incObj/36 Spikes.asm
togepat:	include	"_maps/Spikes.asm"	; disasm: Map_Spike
