; ===========================================================================
; YARI.ASM
; Original file date 1991-03-28, ROM range 0125D8-0126A7 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/16 Harpoon.asm
; ---------------------------------------------------------------------------
; Object 16 - harpoon (LZ)
; ---------------------------------------------------------------------------

yari:	; disasm: Harpoon
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Harp_Index(pc,d0.w),d1
		jmp	Harp_Index(pc,d1.w)
; ===========================================================================
Harp_Index:	dc.w Harp_Main-Harp_Index
		dc.w Harp_Move-Harp_Index
		dc.w Harp_Wait-Harp_Index

harp_time = objoff_30		; time between stabbing/retracting
; ===========================================================================

Harp_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#yaripat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Harpoon,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	userflag(a0),mstno(a0) ; get type (vert/horiz)
		move.b	#$14,sprhsize(a0)
		move.w	#60,harp_time(a0) ; set time to 1 second

Harp_Move:	; Routine 2
		lea	(Ani_Harp).l,a1
		bsr.w	patchg
		moveq	#0,d0
		move.b	patno(a0),d0	; get frame number
		move.b	.types(pc,d0.w),colino(a0) ; get collision type
		bra.w	frameoutchk

.types:
		dc.b $9B, $9C, $9D, $9E, $9F, $A0
		even

Harp_Wait:	; Routine 4
		subq.w	#1,harp_time(a0) ; decrement timer
		bpl.s	.chkdel		; branch if time remains
		move.w	#60,harp_time(a0) ; reset timer
		subq.b	#2,r_no0(a0) ; run "Harp_Move" subroutine
		bchg	#0,mstno(a0)	; reverse animation

.chkdel:
		bra.w	frameoutchk

; ---- end _incObj/16 Harpoon.asm
		include	"_anim/Harpoon.asm"
yaripat:	include	"_maps/Harpoon.asm"	; disasm: Map_Harp
