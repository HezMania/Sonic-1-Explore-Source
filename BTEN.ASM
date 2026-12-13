; ===========================================================================
; BTEN.ASM
; Original file date 1991-04-21, ROM range 01790A-017A0F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/7D Hidden Bonuses.asm
; ---------------------------------------------------------------------------
; Object 7D - hidden points at the end of a level
; ---------------------------------------------------------------------------

bten:	; disasm: HiddenBonus
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Bonus_Index(pc,d0.w),d1
		jmp	Bonus_Index(pc,d1.w)
; ===========================================================================
Bonus_Index:	dc.w Bonus_Main-Bonus_Index
		dc.w Bonus_Display-Bonus_Index

bonus_timelen = objoff_30		; length of time to display bonus sprites
; ===========================================================================

Bonus_Main:	; Routine 0
		moveq	#$10,d2
		move.w	d2,d3
		add.w	d3,d3
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d2,d0
		cmp.w	d3,d0
		bhs.s	.chkdel
		move.w	yposi(a1),d1
		sub.w	yposi(a0),d1
		add.w	d2,d1
		cmp.w	d3,d1
		bhs.s	.chkdel
		tst.w	(editmode).w
		bne.s	.chkdel
		tst.b	(specflag).w
		bne.s	.chkdel
		addq.b	#2,r_no0(a0)
		move.l	#btenpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Hidden_Points,0,1),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#0,sprpri(a0)
		move.b	#$10,sprhsize(a0)
		move.b	userflag(a0),patno(a0)
		move.w	#119,bonus_timelen(a0) ; set display time to 2 seconds
		move.w	#sfx_Bonus,d0
		jsr	(soundset).l	; play bonus sound
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	.points(pc,d0.w),d0 ; load bonus points array
		jsr	(scoreup).l

.chkdel:
		out_of_range.s	.delete
		rts

.delete:
		jmp	(frameout).l

; ===========================================================================
.points:	dc.w 0			; Bonus points array
		dc.w 1000
		dc.w 100
	if FixBugs
		; Fix the Hidden Points bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Hidden_Points_bug_in_Sonic_1
		dc.w 10
	else
		dc.w 1 ; This is the wrong number of points.
	endif
; ===========================================================================

Bonus_Display:	; Routine 2
		subq.w	#1,bonus_timelen(a0) ; decrement display time
		bmi.s	Bonus_Display_Delete		; if time is zero, branch
		out_of_range.s	Bonus_Display_Delete
		jmp	(actionsub).l

Bonus_Display_Delete:	
		jmp	(frameout).l

; ---- end _incObj/7D Hidden Bonuses.asm
btenpat:	include	"_maps/Hidden Bonuses.asm"	; disasm: Map_Bonus
