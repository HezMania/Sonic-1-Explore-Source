; ===========================================================================
; SWITCH2.ASM
; Original file date 1991-04-05, ROM range 00C3B8-00C55B (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original SWITCH2.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [SWITCH2.ASM:56] 乗ったかどうかのチェック
;     "Check whether something is standing on it"
;     (annotates: tst.b r_no1(a0))



; ---- begin _incObj/32 Button.asm

; ---------------------------------------------------------------------------
; Object 32 - buttons (MZ, SYZ, LZ, SBZ)
; ---------------------------------------------------------------------------

switch2:	; disasm: Button
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	But_Index(pc,d0.w),d1
		jmp	But_Index(pc,d1.w)
; ===========================================================================
But_Index:	dc.w But_Main-But_Index
		dc.w But_Pressed-But_Index
; ===========================================================================

But_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#switch2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Button+4,2,0),sproffset(a0) ; MZ specific code
		cmpi.b	#id_MZ,(stageno).w ; is level Marble Zone?
		beq.s	But_IsMZ	; if yes, branch

		move.w	#make_art_tile(ArtTile_Button+4,0,0),sproffset(a0)	; SYZ, LZ and SBZ specific code

But_IsMZ:
	if CB_FlashButtons
		cmpi.b	#id_SYZ,(stageno).w
		beq.s	.blink
		cmpi.b	#id_SBZ,(stageno).w
		beq.s	.blink
	if CB_TestTerrain
		tst.b	(stageno).w
		bne.s	.normal
		tst.b	(cbTestZoneMode).w
		beq.s	.normal
		move.w	#ArtTile_TestButton+4,sproffset(a0)
	else
		bra.s	.normal
	endif
.blink:
		bset	#5,userflag(a0)	; original unpressed blink, keep switch number
.normal:
	endif
		move.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#4,sprpri(a0)
		addq.w	#3,yposi(a0)

But_Pressed:	; Routine 2
		tst.b	actflg(a0)
		bpl.s	But_Display
		move.w	#$1B,d1
		move.w	#5,d2
		move.w	#5,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		bclr	#0,patno(a0)	; use "unpressed" frame
		move.b	userflag(a0),d0
		andi.w	#$F,d0
		lea	(switchflag).w,a3
		lea	(a3,d0.w),a3
		moveq	#0,d3
		btst	#6,userflag(a0)
		beq.s	loc_BDB2
		moveq	#7,d3

loc_BDB2:
		tst.b	userflag(a0)
		bpl.s	loc_BDBE
		bsr.w	But_MZBlock
		bne.s	loc_BDC8

loc_BDBE:
		tst.b	obSolid(a0)
		bne.s	loc_BDC8
		bclr	d3,(a3)
		bra.s	loc_BDDE
; ===========================================================================

loc_BDC8:
		tst.b	(a3)
		bne.s	loc_BDD6
		move.w	#sfx_Switch,d0
		jsr	(soundset).l	; play switch sound

loc_BDD6:
		bset	d3,(a3)
		bset	#0,patno(a0)	; use "pressed" frame

loc_BDDE:
		btst	#5,userflag(a0)
		beq.s	But_Display
		subq.b	#1,pattim(a0)
		bpl.s	But_Display
		move.b	#7,pattim(a0)
		bchg	#1,patno(a0)

But_Display:
	if FixBugs
		; Objects shouldn't call DisplaySprite and DeleteObject on
		; the same frame or else cause a null-pointer dereference.
		out_of_range.w	But_Delete
		bra.w	actionsub
	else
		bsr.w	actionsub
		out_of_range.w	But_Delete
		rts
	endif
; ===========================================================================

But_Delete:
		bsr.w	frameout
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


But_MZBlock:
		move.w	d3,-(sp)
		move.w	xposi(a0),d2
		move.w	yposi(a0),d3
		subi.w	#$10,d2
		subq.w	#8,d3
		move.w	#$20,d4
		move.w	#$10,d5
		lea	(v_lvlobjspace).w,a1 ; begin checking object RAM
		move.w	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d6

But_MZLoop:
		tst.b	actflg(a1)
		bpl.s	loc_BE4E
		cmpi.b	#box_act,actno(a1) ; is the object a green MZ block?
		beq.s	loc_BE5E	; if yes, branch

loc_BE4E:
		lea	actwide(a1),a1	; check next object
		dbf	d6,But_MZLoop	; repeat $5F times

		move.w	(sp)+,d3
		moveq	#0,d0

locret_BE5A:
		rts
; ===========================================================================
But_MZData:	dc.b $10, $10
; ===========================================================================

loc_BE5E:
		moveq	#1,d0
		andi.w	#$3F,d0
		add.w	d0,d0
		lea	But_MZData-2(pc,d0.w),a2
		move.b	(a2)+,d1
		ext.w	d1
		move.w	xposi(a1),d0
		sub.w	d1,d0
		sub.w	d2,d0
		bcc.s	loc_BE80
		add.w	d1,d1
		add.w	d1,d0
		bcs.s	loc_BE84
		bra.s	loc_BE4E
; ===========================================================================

loc_BE80:
		cmp.w	d4,d0
		bhi.s	loc_BE4E

loc_BE84:
		move.b	(a2)+,d1
		ext.w	d1
		move.w	yposi(a1),d0
		sub.w	d1,d0
		sub.w	d3,d0
		bcc.s	loc_BE9A
		add.w	d1,d1
		add.w	d1,d0
		bcs.s	loc_BE9E
		bra.s	loc_BE4E
; ===========================================================================

loc_BE9A:
		cmp.w	d5,d0
		bhi.s	loc_BE4E

loc_BE9E:
		move.w	(sp)+,d3
		moveq	#1,d0
		rts
; End of function But_MZBlock

; ---- end _incObj/32 Button.asm
switch2pat:	include	"_maps/Button.asm"	; disasm: Map_But
