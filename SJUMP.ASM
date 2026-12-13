; ===========================================================================
; SJUMP.ASM
; Original file date 1991-02-28, ROM range 00E14C-00E3F5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/41 Springs.asm
; ---------------------------------------------------------------------------
; Object 41 - springs
; ---------------------------------------------------------------------------

sjump:	; disasm: Springs
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Spring_Index(pc,d0.w),d1
		jsr	Spring_Index(pc,d1.w)
		bsr.w	actionsub
		out_of_range.w	frameout
		rts
; ===========================================================================
Spring_Index:	dc.w Spring_Main-Spring_Index
		dc.w Spring_Up-Spring_Index
		dc.w Spring_AniUp-Spring_Index
		dc.w Spring_ResetUp-Spring_Index
		dc.w Spring_LR-Spring_Index
		dc.w Spring_AniLR-Spring_Index
		dc.w Spring_ResetLR-Spring_Index
		dc.w Spring_Dwn-Spring_Index
		dc.w Spring_AniDwn-Spring_Index
		dc.w Spring_ResetDwn-Spring_Index

spring_pow = objoff_30			; power of current spring

Spring_Powers:	dc.w -$1000		; power of red spring
		dc.w -$A00		; power of yellow spring
; ===========================================================================

Spring_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#sjumppat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Spring_Horizontal,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#4,sprpri(a0)
		move.b	userflag(a0),d0
		btst	#4,d0		; does the spring face left/right?
		beq.s	Spring_NotLR	; if not, branch

		move.b	#8,r_no0(a0) ; use "Spring_LR" routine
		move.b	#1,mstno(a0)
		move.b	#3,patno(a0)
		move.w	#make_art_tile(ArtTile_Spring_Vertical,0,0),sproffset(a0)
		move.b	#8,sprhsize(a0)

Spring_NotLR:
		btst	#5,d0		; does the spring face downwards?
		beq.s	Spring_NotDwn	; if not, branch

		move.b	#$E,r_no0(a0) ; use "Spring_Dwn" routine
		bset	#1,cddat(a0)

Spring_NotDwn:
		btst	#1,d0
		beq.s	loc_DB72
		bset	#5,sproffset(a0)

loc_DB72:
		andi.w	#$F,d0
		move.w	Spring_Powers(pc,d0.w),spring_pow(a0)
		rts
; ===========================================================================

Spring_Up:	; Routine 2
		move.w	#$1B,d1
		move.w	#8,d2
		move.w	#$10,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		tst.b	obSolid(a0)	; is Sonic on top of the spring?
		bne.s	Spring_BounceUp	; if yes, branch
		rts
; ===========================================================================

Spring_BounceUp:
		addq.b	#2,r_no0(a0)
		addq.w	#8,yposi(a1)
		move.w	spring_pow(a0),yspeed(a1) ; move Sonic upwards
		bset	#1,cddat(a1)
		bclr	#3,cddat(a1)
		move.b	#id_Spring,mstno(a1) ; use "bouncing" animation
		move.b	#2,r_no0(a1)
		bclr	#3,cddat(a0)
		clr.b	obSolid(a0)
		move.w	#sfx_Spring,d0
		jsr	(soundset).l	; play spring sound

Spring_AniUp:	; Routine 4
		lea	(Ani_Spring).l,a1
		bra.w	patchg
; ===========================================================================

Spring_ResetUp:	; Routine 6
		move.b	#1,obPrevAni(a0) ; reset animation
		subq.b	#4,r_no0(a0) ; goto "Spring_Up" routine
		rts
; ===========================================================================

Spring_LR:	; Routine 8
		move.w	#$13,d1
		move.w	#$E,d2
		move.w	#$F,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		cmpi.b	#2,r_no0(a0)
		bne.s	loc_DC0C
		move.b	#8,r_no0(a0)

loc_DC0C:
		btst	#5,cddat(a0)
		bne.s	Spring_BounceLR
		rts
; ===========================================================================

Spring_BounceLR:
		addq.b	#2,r_no0(a0)
		move.w	spring_pow(a0),xspeed(a1) ; move Sonic to the left
		addq.w	#8,xposi(a1)
		btst	#0,cddat(a0)	; is object flipped?
		bne.s	Spring_Flipped	; if yes, branch
		subi.w	#$10,xposi(a1)
		neg.w	xspeed(a1)	; move Sonic to the right

Spring_Flipped:
		move.w	#15,falltimer(a1)
		move.w	xspeed(a1),mspeed(a1)
		bchg	#0,cddat(a1)
		btst	#2,cddat(a1)
		bne.s	loc_DC56
		move.b	#id_Walk,mstno(a1)	; use walking animation

loc_DC56:
		bclr	#5,cddat(a0)
		bclr	#5,cddat(a1)
		move.w	#sfx_Spring,d0
		jsr	(soundset).l	; play spring sound

Spring_AniLR:	; Routine $A
		lea	(Ani_Spring).l,a1
		bra.w	patchg
; ===========================================================================

Spring_ResetLR:	; Routine $C
		move.b	#2,obPrevAni(a0) ; reset animation
		subq.b	#4,r_no0(a0) ; goto "Spring_LR" routine
		rts
; ===========================================================================

Spring_Dwn:	; Routine $E
		move.w	#$1B,d1
		move.w	#8,d2
		move.w	#$10,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		cmpi.b	#2,r_no0(a0)
		bne.s	loc_DCA4
		move.b	#$E,r_no0(a0)

loc_DCA4:
		tst.b	obSolid(a0)
		bne.s	locret_DCAE
		tst.w	d4
		bmi.s	Spring_BounceDwn

locret_DCAE:
		rts
; ===========================================================================

Spring_BounceDwn:
		addq.b	#2,r_no0(a0)
		subq.w	#8,yposi(a1)
		move.w	spring_pow(a0),yspeed(a1)
		neg.w	yspeed(a1)	; move Sonic downwards
		bset	#1,cddat(a1)
		bclr	#3,cddat(a1)
		move.b	#2,r_no0(a1)
		bclr	#3,cddat(a0)
		clr.b	obSolid(a0)
		move.w	#sfx_Spring,d0
		jsr	(soundset).l	; play spring sound

Spring_AniDwn:	; Routine $10
		lea	(Ani_Spring).l,a1
		bra.w	patchg
; ===========================================================================

Spring_ResetDwn:
		; Routine $12
		move.b	#1,obPrevAni(a0) ; reset animation
		subq.b	#4,r_no0(a0) ; goto "Spring_Dwn" routine
		rts

; ---- end _incObj/41 Springs.asm
		include	"_anim/Springs.asm"
sjumppat:	include	"_maps/Springs.asm"	; disasm: Map_Spring
