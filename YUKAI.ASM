; ===========================================================================
; YUKAI.ASM
; Original file date 1991-04-10, ROM range 016C92-016DCF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/70 Girder Block.asm
; ---------------------------------------------------------------------------
; Object 70 - large girder block (SBZ)
; ---------------------------------------------------------------------------

yukai:	; disasm: Girder
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Gird_Index(pc,d0.w),d1
		jmp	Gird_Index(pc,d1.w)
; ===========================================================================
Gird_Index:	dc.w Gird_Main-Gird_Index
		dc.w Gird_Action-Gird_Index

gird_origX = objoff_32		; original x-axis position
gird_origY = objoff_30		; original y-axis position
gird_time = objoff_34		; duration for movement in a direction
gird_set = objoff_38		; which movement settings to use (0/8/16/24)
gird_delay = objoff_3A		; delay for movement
; ===========================================================================

Gird_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#yukaipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Girder,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$60,sprhsize(a0)
		move.b	#$18,sprvs(a0)
		move.w	xposi(a0),gird_origX(a0)
		move.w	yposi(a0),gird_origY(a0)
		bsr.w	Gird_ChgMove

Gird_Action:	; Routine 2
		move.w	xposi(a0),-(sp)
		tst.w	gird_delay(a0)
		beq.s	.beginmove
		subq.w	#1,gird_delay(a0)
		bne.s	.solid

.beginmove:
		jsr	(speedset2).l
		subq.w	#1,gird_time(a0) ; decrement movement duration
		bne.s	.solid		; if time remains, branch
		bsr.w	Gird_ChgMove	; if time is zero, branch

.solid:
		move.w	(sp)+,d4
		tst.b	actflg(a0)
		bpl.s	.chkdel
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		moveq	#0,d2
		move.b	sprvs(a0),d2
		move.w	d2,d3
		addq.w	#1,d3
		bsr.w	atariridesub

.chkdel:
		out_of_range.s	.delete,gird_origX(a0)
		jmp	(actionsub).l

.delete:
		jmp	(frameout).l
; ===========================================================================

Gird_ChgMove:
		move.b	gird_set(a0),d0
		andi.w	#$18,d0
		lea	(.settings).l,a1
		lea	(a1,d0.w),a1
		move.w	(a1)+,xspeed(a0)
		move.w	(a1)+,yspeed(a0)
		move.w	(a1)+,gird_time(a0)
		addq.b	#8,gird_set(a0)	; use next settings
		move.w	#7,gird_delay(a0)
		rts
; ===========================================================================
.settings:	;   x-speed, y-speed, duration
		dc.w   $100,	 0,   $60,     0 ; right
		dc.w	  0,  $100,   $30,     0 ; down
		dc.w  -$100,  -$40,   $60,     0 ; up/left
		dc.w	  0, -$100,   $18,     0 ; up

; ---- end _incObj/70 Girder Block.asm
yukaipat:	include	"_maps/Girder Block.asm"	; disasm: Map_Gird
