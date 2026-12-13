; ===========================================================================
; KAGEB.ASM
; Original file date 1990-12-27, ROM range 00E862-00E923 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/44 GHZ Edge Walls.asm
; ---------------------------------------------------------------------------
; Object 44 - edge walls (GHZ)
; ---------------------------------------------------------------------------

kageb:	; disasm: EdgeWalls
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Edge_Index(pc,d0.w),d1
		jmp	Edge_Index(pc,d1.w)
; ===========================================================================
Edge_Index:	dc.w Edge_Main-Edge_Index
		dc.w Edge_Solid-Edge_Index
		dc.w Edge_Display-Edge_Index
; ===========================================================================

Edge_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#kagebpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Edge_Wall,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#8,sprhsize(a0)
		move.b	#6,sprpri(a0)
		move.b	userflag(a0),patno(a0) ; copy object type number to frame number
		bclr	#4,patno(a0)	; clear 4th bit (deduct $10)
		beq.s	Edge_Solid	; make object solid if 4th bit = 0
		addq.b	#2,r_no0(a0)
		bra.s	Edge_Display	; don't make it solid if 4th bit = 1
; ===========================================================================

Edge_Solid:	; Routine 2
		move.w	#$13,d1
		move.w	#$28,d2
		bsr.w	atarichksub

Edge_Display:	; Routine 4
	if FixBugs
		; Objects shouldn't call DisplaySprite and DeleteObject on
		; the same frame, or else cause a null-pointer dereference.
		out_of_range.w	frameout
		bra.w	actionsub
	else
		bsr.w	actionsub
		out_of_range.w	frameout
		rts
	endif

; ---- end _incObj/44 GHZ Edge Walls.asm
kagebpat:	include	"_maps/GHZ Edge Walls.asm"	; disasm: Map_Edge
