; ===========================================================================
; YUKAE.ASM
; Original file date 1991-04-09, ROM range 016760-0168AD (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/6C SBZ Vanishing Platforms.asm
; ---------------------------------------------------------------------------
; Object 6C - vanishing platforms (SBZ)
; ---------------------------------------------------------------------------

yukae:	; disasm: VanishPlatform
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	VanP_Index(pc,d0.w),d1
		jmp	VanP_Index(pc,d1.w)
; ===========================================================================
VanP_Index:	dc.w VanP_Main-VanP_Index
		dc.w VanP_Vanish-VanP_Index
		dc.w VanP_Appear-VanP_Index
		dc.w loc_16068-VanP_Index

vanp_timer = objoff_30		; counter for time until event
vanp_timelen = objoff_32	; time between events (general)
; ===========================================================================

VanP_Main:	; Routine 0
		addq.b	#6,r_no0(a0)
		move.l	#yukaepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Vanishing_Block,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#4,sprpri(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; get object type
		andi.w	#$F,d0		; read only the 2nd digit
		addq.w	#1,d0		; add 1
		lsl.w	#7,d0		; multiply by $80
		move.w	d0,d1
		subq.w	#1,d0
		move.w	d0,vanp_timer(a0)
		move.w	d0,vanp_timelen(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; get object type
		andi.w	#$F0,d0		; read only the 1st digit
		addi.w	#$80,d1
		mulu.w	d1,d0
		lsr.l	#8,d0
		move.w	d0,objoff_36(a0)
		subq.w	#1,d1
		move.w	d1,objoff_38(a0)

loc_16068:	; Routine 6
		move.w	(gametimer).w,d0
		sub.w	objoff_36(a0),d0
		and.w	objoff_38(a0),d0
		bne.s	.animate
		subq.b	#4,r_no0(a0) ; goto VanP_Vanish next
		bra.s	VanP_Vanish
; ===========================================================================

.animate:
		lea	(Ani_Van).l,a1
		jsr	(patchg).l
		bra.w	frameoutchk
; ===========================================================================

VanP_Vanish:	; Routine 2
VanP_Appear:	; Routine 4
		subq.w	#1,vanp_timer(a0)
		bpl.s	.wait
		move.w	#127,vanp_timer(a0)
		tst.b	mstno(a0)	; is platform vanishing?
		beq.s	.isvanishing	; if yes, branch
		move.w	vanp_timelen(a0),vanp_timer(a0)

.isvanishing:
		bchg	#0,mstno(a0)

.wait:
		lea	(Ani_Van).l,a1
		jsr	(patchg).l
		btst	#1,patno(a0)	; has platform vanished?
		bne.s	.notsolid	; if yes, branch
	if CB_BlockPlatforms
		; YUKAE:155-160, ($20+22)/2 horizontal radius. Use the
		; existing obSolid release path as soon as the block blinks out.
		moveq	#27,d1
		moveq	#16,d2
		moveq	#17,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l
		bra.w	frameoutchk
	else
		cmpi.b	#2,r_no0(a0)
		bne.s	.loc_160D6
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(rideonchk).l
		bra.w	frameoutchk
; ===========================================================================

.loc_160D6:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(ridechk).l
		move.w	xposi(a0),d2
		jsr	(rideplayset).l
		bra.w	frameoutchk
; ===========================================================================

	endif
.notsolid:
		btst	#3,cddat(a0)
		beq.s	.display
		lea	(v_player).w,a1
		bclr	#3,cddat(a1)
		bclr	#3,cddat(a0)
		move.b	#2,r_no0(a0)
		clr.b	obSolid(a0)

.display:
		bra.w	frameoutchk

; ---- end _incObj/6C SBZ Vanishing Platforms.asm
		include	"_anim/SBZ Vanishing Platforms.asm"
yukaepat:	include	"_maps/SBZ Vanishing Platforms.asm"	; disasm: Map_VanP
