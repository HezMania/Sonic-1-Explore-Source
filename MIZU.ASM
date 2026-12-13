; ===========================================================================
; MIZU.ASM
; Original file date 1991-04-03, ROM range 013172-0132AB (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/65 Waterfalls.asm
; ---------------------------------------------------------------------------
; Object 65 - waterfalls (LZ)
; ---------------------------------------------------------------------------

mizu:	; disasm: Waterfall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	WFall_Index(pc,d0.w),d1
		jmp	WFall_Index(pc,d1.w)
; ===========================================================================
WFall_Index:	dc.w WFall_Main-WFall_Index
		dc.w WFall_Animate-WFall_Index
		dc.w WFall_ChkDel-WFall_Index
		dc.w WFall_OnWater-WFall_Index
		dc.w loc_12B36-WFall_Index
; ===========================================================================

WFall_Main:	; Routine 0
		addq.b	#4,r_no0(a0)
		move.l	#mizupat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Splash,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#1,sprpri(a0)
		move.b	userflag(a0),d0 ; get object type
		bpl.s	.under80	; branch if $00-$7F
		bset	#7,sproffset(a0)

.under80:
		andi.b	#$F,d0		; read only the 2nd digit
		move.b	d0,patno(a0)	; set frame number
		cmpi.b	#9,d0		; is object type $x9 ?
		bne.s	WFall_ChkDel	; if not, branch

		clr.b	sprpri(a0)	; object is in front of Sonic
		subq.b	#2,r_no0(a0) ; goto WFall_Animate next
		btst	#6,userflag(a0) ; is object type $49 ?
		beq.s	.not49		; if not, branch

		move.b	#6,r_no0(a0) ; goto WFall_OnWater next

.not49:
		btst	#5,userflag(a0) ; is object type $A9 ?
		beq.s	WFall_Animate	; if not, branch
		move.b	#8,r_no0(a0) ; goto loc_12B36 next

WFall_Animate:	; Routine 2
		lea	(Ani_WFall).l,a1
		jsr	(patchg).l

WFall_ChkDel:	; Routine 4
		bra.w	frameoutchk
; ===========================================================================

WFall_OnWater:	; Routine 6
		move.w	(waterposi).w,d0
		subi.w	#$10,d0
		move.w	d0,yposi(a0)	; match object position to water height
		bra.s	WFall_Animate
; ===========================================================================

loc_12B36:	; Routine 8
		bclr	#7,sproffset(a0)
		cmpi.b	#7,(mapwka+$80*2+6).w
		bne.s	.animate
		bset	#7,sproffset(a0)

.animate:
		bra.s	WFall_Animate

; ---- end _incObj/65 Waterfalls.asm
		include	"_anim/Waterfalls.asm"
mizupat:	include	"_maps/Waterfalls.asm"	; disasm: Map_WFall
