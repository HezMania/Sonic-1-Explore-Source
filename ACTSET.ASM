; ===========================================================================
; ACTSET.ASM
; Original file date 1991-04-29, ROM range 00DF68-00E14B (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---------------------------------------------------------------------------
; Subroutine to load a level's objects
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


actsetchk:	; disasm: ObjPosLoad
		moveq	#0,d0
		move.b	(actset_rno).w,d0
		move.w	OPL_Index(pc,d0.w),d0
		jmp	OPL_Index(pc,d0.w)
; End of function ObjPosLoad

; ===========================================================================
OPL_Index:	dc.w OPL_Main-OPL_Index
		dc.w OPL_Next-OPL_Index
; ===========================================================================

OPL_Main:
		addq.b	#2,(actset_rno).w
		move.w	(stageno).w,d0
		lsl.b	#6,d0
		lsr.w	#4,d0
		lea	(asettbl).l,a0
		movea.l	a0,a1
		adda.w	(a0,d0.w),a0
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		beq.s	.regularList
		lea	(CBZoneObjects).l,a0
.regularList:
	endif
		move.l	a0,(asetadr).w
		move.l	a0,(asetadr+4).w
		adda.w	2(a1,d0.w),a1
		move.l	a1,(asetadr+8).w
		move.l	a1,(asetadr+$C).w
		lea	(flagworkcnt).w,a2
		move.w	#$101,(a2)+
	if FixBugs
		move.w	#(flagworkcnt_end-flagworkcnt-2)/4-1,d0
	else
		; This clears longwords, but the loop counter is measured in words!
		; This causes $17C bytes to be cleared instead of $BE.
		move.w	#(flagworkcnt_end-flagworkcnt-2)/2-1,d0
	endif

OPL_ClrList:
		clr.l	(a2)+
		dbf	d0,OPL_ClrList	; clear pre-destroyed object list

	if FixBugs
		; Clear the last word, since the above loop only does longwords.
		if (flagworkcnt_end-flagworkcnt-2)&2
			clr.w	(a2)+
		endif
	endif

		lea	(flagworkcnt).w,a2
		moveq	#0,d2
		move.w	(scra_h_posit).w,d6
		subi.w	#$80,d6
		bhs.s	loc_D93C
		moveq	#0,d6

loc_D93C:
		andi.w	#$FF80,d6
		movea.l	(asetadr).w,a0

loc_D944:
		cmp.w	(a0),d6
		bls.s	loc_D956
		tst.b	4(a0)
		bpl.s	loc_D952
		move.b	(a2),d2
		addq.b	#1,(a2)

loc_D952:
		addq.w	#6,a0
		bra.s	loc_D944
; ===========================================================================

loc_D956:
		move.l	a0,(asetadr).w
		movea.l	(asetadr+4).w,a0
		subi.w	#$80,d6
		blo.s	loc_D976

loc_D964:
		cmp.w	(a0),d6
		bls.s	loc_D976
		tst.b	4(a0)
		bpl.s	loc_D972
		addq.b	#1,1(a2)

loc_D972:
		addq.w	#6,a0
		bra.s	loc_D964
; ===========================================================================

loc_D976:
		move.l	a0,(asetadr+4).w
		move.w	#-1,(asetposi).w

OPL_Next:
		lea	(flagworkcnt).w,a2
		moveq	#0,d2
		move.w	(scra_h_posit).w,d6
		andi.w	#$FF80,d6
		cmp.w	(asetposi).w,d6
		beq.w	locret_DA3A
		bge.s	loc_D9F6
		move.w	d6,(asetposi).w
		movea.l	(asetadr+4).w,a0
		subi.w	#$80,d6
		blo.s	loc_D9D2

loc_D9A6:
		cmp.w	-6(a0),d6
		bge.s	loc_D9D2
		subq.w	#6,a0
		tst.b	4(a0)
		bpl.s	loc_D9BC
		subq.b	#1,1(a2)
		move.b	1(a2),d2

loc_D9BC:
		bsr.w	loc_DA3C
		bne.s	loc_D9C6
		subq.w	#6,a0
		bra.s	loc_D9A6
; ===========================================================================

loc_D9C6:
		tst.b	4(a0)
		bpl.s	loc_D9D0
		addq.b	#1,1(a2)

loc_D9D0:
		addq.w	#6,a0

loc_D9D2:
		move.l	a0,(asetadr+4).w
		movea.l	(asetadr).w,a0
		addi.w	#$300,d6

loc_D9DE:
		cmp.w	-6(a0),d6
		bgt.s	loc_D9F0
		tst.b	-2(a0)
		bpl.s	loc_D9EC
		subq.b	#1,(a2)

loc_D9EC:
		subq.w	#6,a0
		bra.s	loc_D9DE
; ===========================================================================

loc_D9F0:
		move.l	a0,(asetadr).w
		rts
; ===========================================================================

loc_D9F6:
		move.w	d6,(asetposi).w
		movea.l	(asetadr).w,a0
		addi.w	#$280,d6

loc_DA02:
		cmp.w	(a0),d6
		bls.s	loc_DA16
		tst.b	4(a0)
		bpl.s	loc_DA10
		move.b	(a2),d2
		addq.b	#1,(a2)

loc_DA10:
		bsr.w	loc_DA3C
		beq.s	loc_DA02
	if FixBugs
		; Fix a remember sprite related bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_a_remember_sprite_related_bug
		tst.b	4(a0)		; was this object a remember state?
		bpl.s	loc_DA16	; if not, branch
		subq.b	#1,(a2)		; move right counter back
	endif

loc_DA16:
		move.l	a0,(asetadr).w
		movea.l	(asetadr+4).w,a0
		subi.w	#$300,d6
		blo.s	loc_DA36

loc_DA24:
		cmp.w	(a0),d6
		bls.s	loc_DA36
		tst.b	4(a0)
		bpl.s	loc_DA32
		addq.b	#1,1(a2)

loc_DA32:
		addq.w	#6,a0
		bra.s	loc_DA24
; ===========================================================================

loc_DA36:
		move.l	a0,(asetadr+4).w

locret_DA3A:
		rts
; ===========================================================================

loc_DA3C:
		tst.b	4(a0)
		bpl.s	OPL_MakeItem
	if FixBugs
		; Fix a remember sprite related bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_a_remember_sprite_related_bug
		btst	#7,2(a2,d2.w)
	else
		bset	#7,2(a2,d2.w)
	endif
		beq.s	OPL_MakeItem
		addq.w	#6,a0
		moveq	#0,d0
		rts
; ===========================================================================

OPL_MakeItem:
		bsr.w	actwkchk
		bne.s	locret_DA8A
		move.w	(a0)+,xposi(a1)
		move.w	(a0)+,d0
		move.w	d0,d1
		andi.w	#$FFF,d0
		move.w	d0,yposi(a1)
		rol.w	#2,d1
		andi.b	#3,d1
		move.b	d1,actflg(a1)
		move.b	d1,cddat(a1)
		move.b	(a0)+,d0
		bpl.s	loc_DA80
	if FixBugs
		; Fix a remember sprite related bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_a_remember_sprite_related_bug
		bset	#7,2(a2,d2.w)		; set as removed
	endif
		andi.b	#$7F,d0
		move.b	d2,cdsts(a1)

loc_DA80:
		_move.b	d0,actno(a1)
		move.b	(a0)+,userflag(a1)
		moveq	#0,d0

locret_DA8A:
		rts

; ---- begin _incObj/sub FindFreeObj.asm
; ---------------------------------------------------------------------------
; Subroutine to find a free object space

; output:
;	a1 = free position in object RAM
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


actwkchk:	; disasm: FindFreeObj
		lea	(v_lvlobjspace).w,a1 ; start address for object RAM
		move.w	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d0

FFree_Loop:
		tst.b	actno(a1)		; is object RAM slot empty?
		beq.s	FFree_Found	; if yes, branch
		lea	actwide(a1),a1	; goto next object RAM slot
		dbf	d0,FFree_Loop	; repeat $5F times

FFree_Found:
		rts

; End of function FindFreeObj


; ---------------------------------------------------------------------------
; Subroutine to find a free object space AFTER the current one

; output:
;	a1 = free position in object RAM
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


actwkchk2:	; disasm: FindNextFreeObj
		movea.l	a0,a1
		move.w	#v_lvlobjend&$FFFF,d0
		sub.w	a0,d0
		lsr.w	#6,d0
		subq.w	#1,d0
		bcs.s	NFree_Found

NFree_Loop:
		tst.b	actno(a1)
		beq.s	NFree_Found
		lea	actwide(a1),a1
		dbf	d0,NFree_Loop

NFree_Found:
		rts

; End of function FindNextFreeObj

; ---- end _incObj/sub FindFreeObj.asm
