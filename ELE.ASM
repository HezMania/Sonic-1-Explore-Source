; ===========================================================================
; ELE.ASM
; Original file date 1991-04-29, ROM range 0168AE-0169D1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/6E Electrocuter.asm
; ---------------------------------------------------------------------------
; Object 6E - electrocution orbs (SBZ)
; ---------------------------------------------------------------------------

ele:	; disasm: Electro
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Elec_Index(pc,d0.w),d1
		jmp	Elec_Index(pc,d1.w)
; ===========================================================================
Elec_Index:	dc.w Elec_Main-Elec_Index
		dc.w Elec_Shock-Elec_Index

elec_freq = objoff_34		; frequency
; ===========================================================================

Elec_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#elepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Electric_Orb,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$28,sprhsize(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; read object type
		lsl.w	#4,d0		; multiply by $10
		subq.w	#1,d0
		move.w	d0,elec_freq(a0)

Elec_Shock:	; Routine 2
		move.w	(gametimer).w,d0
		and.w	elec_freq(a0),d0 ; is it time to zap?
		bne.s	.animate	; if not, branch

		move.b	#1,mstno(a0)	; run "zap" animation
		tst.b	actflg(a0)
		bpl.s	.animate
		move.w	#sfx_Electric,d0
		jsr	(soundset).l	; play electricity sound

.animate:
		lea	(Ani_Elec).l,a1
		jsr	(patchg).l
		move.b	#0,colino(a0)
		cmpi.b	#4,patno(a0)	; is 4th frame displayed?
		bne.s	.display	; if not, branch
		move.b	#$A4,colino(a0) ; if yes, make object hurt Sonic

.display:
		bra.w	frameoutchk

; ---- end _incObj/6E Electrocuter.asm
		include	"_anim/Electrocuter.asm"
elepat:	include	"_maps/Electrocuter.asm"	; disasm: Map_Elec
