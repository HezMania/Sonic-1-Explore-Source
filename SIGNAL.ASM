; ===========================================================================
; SIGNAL.ASM
; Original file date 1991-03-13, ROM range 00EF98-00F05B (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/12 Light.asm
; ---------------------------------------------------------------------------
; Object 12 - lamp (SYZ)
; ---------------------------------------------------------------------------

signal:	; disasm: SpinningLight
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Light_Index(pc,d0.w),d1
		jmp	Light_Index(pc,d1.w)
; ===========================================================================
Light_Index:	dc.w Light_Main-Light_Index
		dc.w Light_Animate-Light_Index
; ===========================================================================

Light_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#signalpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Level,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#6,sprpri(a0)

Light_Animate:	; Routine 2
		subq.b	#1,pattim(a0)
		bpl.s	.chkdel
		move.b	#7,pattim(a0)
		addq.b	#1,patno(a0)
		cmpi.b	#6,patno(a0)
		blo.s	.chkdel
		move.b	#0,patno(a0)

.chkdel:
		out_of_range.w	frameout
		bra.w	actionsub

; ---- end _incObj/12 Light.asm
signalpat	include	"_maps/Light.asm"
