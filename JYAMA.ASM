; ===========================================================================
; JYAMA.ASM
; Original file date 1991-01-19, ROM range 00D6DE-00D7A9 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/3B Purple Rock.asm
; ---------------------------------------------------------------------------
; Object 3B - purple rock (GHZ)
; ---------------------------------------------------------------------------

jyama:	; disasm: PurpleRock
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Rock_Index(pc,d0.w),d1
		jmp	Rock_Index(pc,d1.w)
; ===========================================================================
Rock_Index:	dc.w Rock_Main-Rock_Index
		dc.w Rock_Solid-Rock_Index
; ===========================================================================

Rock_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#jyamapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Purple_Rock,3,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$13,sprhsize(a0)
		move.b	#4,sprpri(a0)

Rock_Solid:	; Routine 2
		move.w	#$1B,d1
		move.w	#$10,d2
		move.w	#$10,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
	if FixBugs
		; Objects shouldn't call DisplaySprite and DeleteObject in
		; the same frame or else cause a null-pointer dereference.
		; This same bugfix can be found in Sonic 2's unused copy of
		; this object.
		out_of_range.w	frameout
		bra.w	actionsub
	else
		bsr.w	actionsub
		out_of_range.w	frameout
		rts
	endif

; ---- end _incObj/3B Purple Rock.asm
; ---- begin _incObj/49 Waterfall Sound.asm
; ---------------------------------------------------------------------------
; Object 49 - waterfall sound effect (GHZ)
; ---------------------------------------------------------------------------

taki:	; disasm: WaterSound
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	WSnd_Index(pc,d0.w),d1
		jmp	WSnd_Index(pc,d1.w)
; ===========================================================================
WSnd_Index:	dc.w WSnd_Main-WSnd_Index
		dc.w WSnd_PlaySnd-WSnd_Index
; ===========================================================================

WSnd_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#4,actflg(a0)

WSnd_PlaySnd:	; Routine 2
		move.b	(v_vbla_byte).w,d0 ; get low byte of VBlank counter
		andi.b	#$3F,d0
		bne.s	WSnd_ChkDel
		move.w	#sfx_Waterfall,d0
		jsr	(soundset).l	; play waterfall sound

WSnd_ChkDel:
		out_of_range.w	frameout
		rts

; ---- end _incObj/49 Waterfall Sound.asm
jyamapat:	include	"_maps/Purple Rock.asm"	; disasm: Map_PRock
