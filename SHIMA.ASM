; ===========================================================================
; SHIMA.ASM
; Original file date 1991-03-11, ROM range 0084B0-008825 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/18 Platforms.asm
; ---------------------------------------------------------------------------
; Object 18 - platforms (GHZ, SYZ, SLZ)
; ---------------------------------------------------------------------------

shima:	; disasm: BasicPlatform
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Plat_Index(pc,d0.w),d1
		jmp	Plat_Index(pc,d1.w)
; ===========================================================================
Plat_Index:	dc.w Plat_Main-Plat_Index
		dc.w Plat_Solid-Plat_Index
		dc.w Plat_Action2-Plat_Index
		dc.w Plat_Delete-Plat_Index
		dc.w Plat_Action-Plat_Index
; ===========================================================================

Plat_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
		move.l	#shimapat2,patbase(a0)
		move.b	#$20,sprhsize(a0)
		cmpi.b	#id_SYZ,(stageno).w ; check if level is SYZ
		bne.s	.notSYZ

		move.l	#z5daipat,patbase(a0) ; SYZ specific code
		move.b	#$20,sprhsize(a0)

.notSYZ:
		cmpi.b	#id_SLZ,(stageno).w ; check if level is SLZ
		bne.s	.notSLZ
		move.l	#z4daipat,patbase(a0) ; SLZ specific code
		move.b	#$20,sprhsize(a0)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
		move.b	#3,userflag(a0)

.notSLZ:
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.w	yposi(a0),objoff_2C(a0)
		move.w	yposi(a0),objoff_34(a0)
		move.w	xposi(a0),objoff_32(a0)
		move.w	#$80,direc(a0)
		moveq	#0,d1
		move.b	userflag(a0),d0
		cmpi.b	#$A,d0		; is object type $A (large platform)?
		bne.s	.setframe	; if not, branch
		addq.b	#1,d1		; use frame #1
		move.b	#$20,sprhsize(a0) ; set width

.setframe:
		move.b	d1,patno(a0)	; set frame to d1

Plat_Solid:	; Routine 2
		tst.b	objoff_38(a0)
		beq.s	loc_7EE0
		subq.b	#4,objoff_38(a0)

loc_7EE0:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		bsr.w	rideonchk

Plat_Action:	; Routine 8
		bsr.w	Plat_Move
		bsr.w	Plat_Nudge
		bsr.w	actionsub
		bra.w	Plat_ChkDel
; ===========================================================================

Plat_Action2:	; Routine 4
		cmpi.b	#$40,objoff_38(a0)
		beq.s	loc_7F06
		addq.b	#4,objoff_38(a0)

loc_7F06:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		bsr.w	ridechk
		move.w	xposi(a0),-(sp)
		bsr.w	Plat_Move
		bsr.w	Plat_Nudge
		move.w	(sp)+,d2
		bsr.w	rideplayset
		bsr.w	actionsub
		bra.w	Plat_ChkDel

		rts

; ---------------------------------------------------------------------------
; Subroutine to move platform slightly when you stand on it
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Plat_Nudge:
		move.b	objoff_38(a0),d0
		bsr.w	sinset
		move.w	#$400,d1
		muls.w	d1,d0
		swap	d0
		add.w	objoff_2C(a0),d0
		move.w	d0,yposi(a0)
		rts
; End of function Plat_Nudge

; ---------------------------------------------------------------------------
; Subroutine to move platforms
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Plat_Move:
		moveq	#0,d0
		move.b	userflag(a0),d0
		andi.w	#$F,d0
		add.w	d0,d0
		move.w	.index(pc,d0.w),d1
		jmp	.index(pc,d1.w)
; End of function Plat_Move

; ===========================================================================
.index:		dc.w .type00-.index, .type01-.index
		dc.w .type02-.index, .type03-.index
		dc.w .type04-.index, .type05-.index
		dc.w .type06-.index, .type07-.index
		dc.w .type08-.index, .type00-.index
		dc.w .type0A-.index, .type0B-.index
		dc.w .type0C-.index
	if CB_Diagonal
		dc.w .shima_ul-.index, .shima_ur-.index, .type00-.index
	endif
; ===========================================================================

.type00:
		rts		; platform 00 doesn't move
; ===========================================================================

.type05:
		move.w	objoff_32(a0),d0
		move.b	direc(a0),d1	; load platform-motion variable
		neg.b	d1		; reverse platform-motion
		addi.b	#$40,d1
		bra.s	.type01_move
; ===========================================================================

.type01:
		move.w	objoff_32(a0),d0
		move.b	direc(a0),d1	; load platform-motion variable
		subi.b	#$40,d1

.type01_move:
		ext.w	d1
		add.w	d1,d0
		move.w	d0,xposi(a0)	; change position on x-axis
		bra.w	.chgmotion
; ===========================================================================

.type0C:
		move.w	objoff_34(a0),d0
		move.b	(sysdirflag+$E).w,d1 ; load platform-motion variable
		neg.b	d1		; reverse platform-motion
		addi.b	#$30,d1
		bra.s	.type02_move
; ===========================================================================

.type0B:
		move.w	objoff_34(a0),d0
		move.b	(sysdirflag+$E).w,d1 ; load platform-motion variable
		subi.b	#$30,d1
		bra.s	.type02_move
; ===========================================================================

.type06:
		move.w	objoff_34(a0),d0
		move.b	direc(a0),d1	; load platform-motion variable
		neg.b	d1		; reverse platform-motion
		addi.b	#$40,d1
		bra.s	.type02_move
; ===========================================================================

.type02:
		move.w	objoff_34(a0),d0
		move.b	direc(a0),d1	; load platform-motion variable
		subi.b	#$40,d1

.type02_move:
		ext.w	d1
		add.w	d1,d0
		move.w	d0,objoff_2C(a0)	; change position on y-axis
		bra.w	.chgmotion
; ===========================================================================

.type03:
		tst.w	objoff_3A(a0)		; is time delay set?
		bne.s	.type03_wait	; if yes, branch
		btst	#3,cddat(a0)	; is Sonic standing on the platform?
		beq.s	.type03_nomove	; if not, branch
		move.w	#30,objoff_3A(a0)	; set time delay to 0.5 seconds

.type03_nomove:
		rts

.type03_wait:
		subq.w	#1,objoff_3A(a0)	; subtract 1 from time
		bne.s	.type03_nomove	; if time is > 0, branch
		move.w	#32,objoff_3A(a0)
		addq.b	#1,userflag(a0) ; change to type 04 (falling)
		rts
; ===========================================================================

.type04:
		tst.w	objoff_3A(a0)
		beq.s	.loc_8048
		subq.w	#1,objoff_3A(a0)
		bne.s	.loc_8048
		btst	#3,cddat(a0)
		beq.s	.loc_8042
		bset	#1,cddat(a1)
		bclr	#3,cddat(a1)
		move.b	#2,r_no0(a1)
		bclr	#3,cddat(a0)
		clr.b	objoff_25(a0)
		move.w	yspeed(a0),yspeed(a1)

.loc_8042:
		move.b	#8,r_no0(a0)

.loc_8048:
		move.l	objoff_2C(a0),d3
		move.w	yspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d3
		move.l	d3,objoff_2C(a0)
		addi.w	#$38,yspeed(a0)
		move.w	(scralim_down).w,d0
		addi.w	#$E0,d0
		cmp.w	objoff_2C(a0),d0
		bhs.s	.locret_8074
		move.b	#6,r_no0(a0)

.locret_8074:
		rts
; ===========================================================================

.type07:
		tst.w	objoff_3A(a0)		; is time delay set?
		bne.s	.type07_wait	; if yes, branch
		lea	(switchflag).w,a2	; load switch statuses
		moveq	#0,d0
		move.b	userflag(a0),d0 ; move object type ($x7) to d0
		lsr.w	#4,d0		; divide d0 by 8, round down
		tst.b	(a2,d0.w)	; has switch no. d0 been pressed?
		beq.s	.type07_nomove	; if not, branch
		move.w	#60,objoff_3A(a0)	; set time delay to 1 second

.type07_nomove:
		rts

.type07_wait:
		subq.w	#1,objoff_3A(a0)	; subtract 1 from time delay
		bne.s	.type07_nomove	; if time is > 0, branch
		addq.b	#1,userflag(a0) ; change to type 08
		rts
; ===========================================================================

.type08:
		subq.w	#2,objoff_2C(a0)	; move platform up
		move.w	objoff_34(a0),d0
		subi.w	#$200,d0
		cmp.w	objoff_2C(a0),d0	; has platform moved $200 pixels?
		bne.s	.type08_nostop	; if not, branch
		clr.b	userflag(a0)	; change to type 00 (stop moving)

.type08_nostop:
		rts
; ===========================================================================

.type0A:
		move.w	objoff_34(a0),d0
		move.b	direc(a0),d1	; load platform-motion variable
		subi.b	#$40,d1
		ext.w	d1
		asr.w	#1,d1
		add.w	d1,d0
		move.w	d0,objoff_2C(a0)	; change position on y-axis

	if CB_Diagonal
		bra.s	.chgmotion
; Same oscillator and rider displacement as the surviving axial platforms.
.shima_ul:
.shima_ur:
		move.b	direc(a0),d1
		subi.b	#$40,d1
		ext.w	d1
		move.w	objoff_34(a0),d0
		add.w	d1,d0
		move.w	d0,objoff_2C(a0)
		btst	#0,userflag(a0)
		bne.s	.storeX
		neg.w	d1
.storeX:
		add.w	objoff_32(a0),d1
		move.w	d1,xposi(a0)
	endif
.chgmotion:
		move.b	(sysdirflag+$1A).w,objoff_26(a0) ; update platform-movement variable
		rts
; ===========================================================================

Plat_ChkDel:
		out_of_range.s	Plat_Delete,objoff_32(a0)
		rts
; ===========================================================================

Plat_Delete:	; Routine 6
		bra.w	frameout

; ---- end _incObj/18 Platforms.asm
Map_Plat_Unused:include	"_maps/Platforms (unused).asm"
shimapat2:	include	"_maps/Platforms (GHZ).asm"	; disasm: Map_Plat_GHZ
z5daipat:	include	"_maps/Platforms (SYZ).asm"	; disasm: Map_Plat_SYZ
z4daipat:	include	"_maps/Platforms (SLZ).asm"	; disasm: Map_Plat_SLZ
