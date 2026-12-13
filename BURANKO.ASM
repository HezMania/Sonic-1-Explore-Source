; ===========================================================================
; BURANKO.ASM
; Original file date 1991-04-16, ROM range 007FD0-00831F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/15 Swinging Platforms (part 1).asm
; ---------------------------------------------------------------------------
; Object 15 - swinging platforms (GHZ, MZ, SLZ)
;           - spiked ball on a chain (SBZ)
; ---------------------------------------------------------------------------

buranko:	; disasm: SwingingPlatform
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Swing_Index(pc,d0.w),d1
		jmp	Swing_Index(pc,d1.w)
; ===========================================================================
Swing_Index:	dc.w Swing_Main-Swing_Index, Swing_SetSolid-Swing_Index
		dc.w Swing_Action2-Swing_Index,	Swing_Delete-Swing_Index
		dc.w Swing_Delete-Swing_Index, Swing_Display-Swing_Index
		dc.w Swing_Action-Swing_Index

swing_origX = objoff_3A		; original x-axis position
swing_origY = objoff_38		; original y-axis position
; ===========================================================================

Swing_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#burankopat,patbase(a0) ; GHZ and MZ specific code
		move.w	#make_art_tile(ArtTile_GHZ_MZ_Swing,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#8,sprvs(a0)
		move.w	yposi(a0),swing_origY(a0)
		move.w	xposi(a0),swing_origX(a0)
		cmpi.b	#id_SLZ,(stageno).w ; check if level is SLZ
		bne.s	.notSLZ

		move.l	#Map_Swing_SLZ,patbase(a0) ; SLZ specific code
		move.w	#make_art_tile(ArtTile_SLZ_Swing,2,0),sproffset(a0)
		move.b	#$20,sprhsize(a0)
		move.b	#$10,sprvs(a0)
		move.b	#$99,colino(a0)

.notSLZ:
		cmpi.b	#id_SBZ,(stageno).w ; check if level is SBZ
		bne.s	.length

		move.l	#fetamapat,patbase(a0) ; SBZ specific code
		move.w	#make_art_tile(ArtTile_SBZ_Swing,0,0),sproffset(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#$18,sprvs(a0)
		move.b	#$86,colino(a0)
		move.b	#$C,r_no0(a0) ; goto Swing_Action next

.length:
		_move.b	actno(a0),d4
		moveq	#0,d1
		lea	userflag(a0),a2 ; move chain length to a2
		move.b	(a2),d1		; move a2 to d1
		move.w	d1,-(sp)
		andi.w	#$F,d1
		move.b	#0,(a2)+
		move.w	d1,d3
		lsl.w	#4,d3
		addq.b	#8,d3
		move.b	d3,objoff_3C(a0)
		subq.b	#8,d3
		tst.b	patno(a0)
		beq.s	.makechain
		addq.b	#8,d3
		subq.w	#1,d1

.makechain:
		bsr.w	actwkchk
		bne.s	.fail
		addq.b	#1,userflag(a0)
		move.w	a1,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		move.b	#$A,r_no0(a1) ; goto Swing_Display next
		_move.b	d4,actno(a1)	; load swinging object
		move.l	patbase(a0),patbase(a1)
		move.w	sproffset(a0),sproffset(a1)
		bclr	#6,sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#4,sprpri(a1)
		move.b	#8,sprhsize(a1)
		move.b	#1,patno(a1)
		move.b	d3,objoff_3C(a1)
		subi.b	#$10,d3
		bcc.s	.notanchor
		move.b	#2,patno(a1)
		move.b	#3,sprpri(a1)
		bset	#6,sproffset(a1)

.notanchor:
		dbf	d1,.makechain ; repeat d1 times (chain length)

.fail:
		move.w	a0,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		move.w	#$4080,direc(a0)
		move.w	#-$200,objoff_3E(a0)
		move.w	(sp)+,d1
		btst	#4,d1		; is object type $1X ?
		beq.s	.not1X	; if not, branch
		move.l	#ballpat,patbase(a0) ; use GHZ ball mappings
		move.w	#make_art_tile(ArtTile_GHZ_Giant_Ball,2,0),sproffset(a0)
		move.b	#1,patno(a0)
		move.b	#2,sprpri(a0)
		move.b	#$81,colino(a0) ; make object hurt when touched

.not1X:
		cmpi.b	#id_SBZ,(stageno).w ; is zone SBZ?
		beq.s	Swing_Action	; if yes, branch

Swing_SetSolid:	; Routine 2
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		moveq	#0,d3
		move.b	sprvs(a0),d3
		bsr.w	rideonchk_h

Swing_Action:	; Routine $C
		bsr.w	Swing_Move
		bsr.w	actionsub
		bra.w	Swing_ChkDel
; ===========================================================================

Swing_Action2:	; Routine 4
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		bsr.w	ridechk
		move.w	xposi(a0),-(sp)
		bsr.w	Swing_Move
		move.w	(sp)+,d2
		moveq	#0,d3
		move.b	sprvs(a0),d3
		addq.b	#1,d3
		bsr.w	rideplayset2
		bsr.w	actionsub
		bra.w	Swing_ChkDel

		rts

; ---- end _incObj/15 Swinging Platforms (part 1).asm

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's position with a platform
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


rideplayset2:	; disasm: MvSonicOnPtfm
		lea	(v_player).w,a1
		move.w	yposi(a0),d0
		sub.w	d3,d0
		bra.s	MvSonic2
; End of function MvSonicOnPtfm

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's position with a platform
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


rideplayset:	; disasm: MvSonicOnPtfm2
		lea	(v_player).w,a1
		move.w	yposi(a0),d0
		subi.w	#9,d0

MvSonic2:
		tst.b	(playerflag).w
		bmi.s	locret_7B62
		cmpi.b	#6,(v_player+r_no0).w
		bhs.s	locret_7B62
		tst.w	(editmode).w
		bne.s	locret_7B62
		moveq	#0,d1
		move.b	sprvs(a1),d1
		sub.w	d1,d0
		move.w	d0,yposi(a1)
		sub.w	xposi(a0),d2
		sub.w	d2,xposi(a1)

locret_7B62:
		rts
; End of function MvSonicOnPtfm2

; ---- begin _incObj/15 Swinging Platforms (part 2).asm
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Swing_Move:
		move.b	(sysdirflag+$1A).w,d0
		move.w	#$80,d1
		btst	#0,cddat(a0)
		beq.s	loc_7B78
		neg.w	d0
		add.w	d1,d0

loc_7B78:
		bra.s	burankoposiset2
; End of function Swing_Move


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


burankoposiset:	; disasm: Obj48_Move
		tst.b	objoff_3D(a0)
		bne.s	loc_7B9C
		move.w	objoff_3E(a0),d0
		addq.w	#8,d0
		move.w	d0,objoff_3E(a0)
		add.w	d0,direc(a0)
		cmpi.w	#$200,d0
		bne.s	loc_7BB6
		move.b	#1,objoff_3D(a0)
		bra.s	loc_7BB6
; ===========================================================================

loc_7B9C:
		move.w	objoff_3E(a0),d0
		subq.w	#8,d0
		move.w	d0,objoff_3E(a0)
		add.w	d0,direc(a0)
		cmpi.w	#-$200,d0
		bne.s	loc_7BB6
		move.b	#0,objoff_3D(a0)

loc_7BB6:
		move.b	direc(a0),d0
; End of function Obj48_Move


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


burankoposiset2:	; disasm: Swing_Move2
		bsr.w	sinset
		move.w	objoff_38(a0),d2
		move.w	objoff_3A(a0),d3
		lea	userflag(a0),a2
		moveq	#0,d6
		move.b	(a2)+,d6

loc_7BCE:
		moveq	#0,d4
		move.b	(a2)+,d4
		lsl.w	#object_size_bits,d4
		addi.l	#playerwk&$FFFFFF,d4
		movea.l	d4,a1
		moveq	#0,d4
		move.b	objoff_3C(a1),d4
		move.l	d4,d5
		muls.w	d0,d4
		asr.l	#8,d4
		muls.w	d1,d5
		asr.l	#8,d5
		add.w	d2,d4
		add.w	d3,d5
		move.w	d4,yposi(a1)
		move.w	d5,xposi(a1)
		dbf	d6,loc_7BCE
		rts
; End of function Swing_Move2

; ===========================================================================

Swing_ChkDel:
		out_of_range.w	Swing_DelAll,objoff_3A(a0)
		rts
; ===========================================================================

Swing_DelAll:
		moveq	#0,d2
		lea	userflag(a0),a2
		move.b	(a2)+,d2

Swing_DelLoop:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1
		bsr.w	frameout2
		dbf	d2,Swing_DelLoop ; repeat for length of chain
		rts
; ===========================================================================

Swing_Delete:	; Routine 6, 8
		bsr.w	frameout
		rts
; ===========================================================================

Swing_Display:	; Routine $A
		bra.w	actionsub

; ---- end _incObj/15 Swinging Platforms (part 2).asm
burankopat:	include	"_maps/Swinging Platforms (GHZ).asm"	; disasm: Map_Swing_GHZ
Map_Swing_SLZ:	include	"_maps/Swinging Platforms (SLZ).asm"
