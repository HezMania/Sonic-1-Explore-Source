; ===========================================================================
; ARUMA.ASM
; Original file date 1991-03-22, ROM range 00E688-00E861 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/43 Roller.asm
; ---------------------------------------------------------------------------
; Object 43 - Roller enemy (SYZ)
; ---------------------------------------------------------------------------

aruma:	; disasm: Roller
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Roll_Index(pc,d0.w),d1
		jmp	Roll_Index(pc,d1.w)
; ===========================================================================
Roll_Index:	dc.w Roll_Main-Roll_Index
		dc.w Roll_Action-Roll_Index
; ===========================================================================

Roll_Main:	; Routine 0
		move.b	#$E,sprvs(a0)
		move.b	#8,sprhs(a0)
		bsr.w	ObjectFall
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	locret_E052
		add.w	d1,yposi(a0)	; match roller's position with the floor
		move.w	#0,yspeed(a0)
		addq.b	#2,r_no0(a0)
		move.l	#arumapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Roller,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$10,sprhsize(a0)

locret_E052:
		rts
; ===========================================================================

Roll_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	Roll_Index2(pc,d0.w),d1
		jsr	Roll_Index2(pc,d1.w)
		lea	(Ani_Roll).l,a1
		bsr.w	patchg
		move.w	xposi(a0),d0
		andi.w	#$FF80,d0
		move.w	(scra_h_posit).w,d1
		subi.w	#$80,d1
		andi.w	#$FF80,d1
		sub.w	d1,d0
		cmpi.w	#$280,d0
		bgt.w	Roll_ChkGone
		bra.w	actionsub
; ===========================================================================

Roll_ChkGone:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	Roll_Delete
		bclr	#7,2(a2,d0.w)

Roll_Delete:
		bra.w	frameout
; ===========================================================================
Roll_Index2:	dc.w Roll_RollChk-Roll_Index2
		dc.w Roll_RollNoChk-Roll_Index2
		dc.w Roll_ChkJump-Roll_Index2
		dc.w Roll_MatchFloor-Roll_Index2
; ===========================================================================

Roll_RollChk:
		move.w	(v_player+xposi).w,d0
		subi.w	#$100,d0
		bcs.s	loc_E0D2
		sub.w	xposi(a0),d0	; check distance between Roller and Sonic
		bcs.s	loc_E0D2
		addq.b	#4,r_no1(a0)
		move.b	#2,mstno(a0)
		move.w	#$700,xspeed(a0) ; move Roller horizontally
		move.b	#$8E,colino(a0) ; make Roller invincible

loc_E0D2:
		addq.l	#4,sp
		rts
; ===========================================================================

Roll_RollNoChk:
		cmpi.b	#2,mstno(a0)
		beq.s	loc_E0F8
		subq.w	#1,objoff_30(a0)
		bpl.s	locret_E0F6
		move.b	#1,mstno(a0)
		move.w	#$700,xspeed(a0)
		move.b	#$8E,colino(a0)

locret_E0F6:
		rts
; ===========================================================================

loc_E0F8:
		addq.b	#2,r_no1(a0)
		rts
; ===========================================================================

Roll_ChkJump:
		bsr.w	Roll_Stop
		bsr.w	speedset2
		bsr.w	emycol_d
		cmpi.w	#-8,d1
		blt.s	Roll_Jump
		cmpi.w	#$C,d1
		bge.s	Roll_Jump
		add.w	d1,yposi(a0)
		rts
; ===========================================================================

Roll_Jump:
		addq.b	#2,r_no1(a0)
		bset	#0,objoff_32(a0)
		beq.s	locret_E12E
		move.w	#-$600,yspeed(a0)	; move Roller vertically

locret_E12E:
		rts
; ===========================================================================

Roll_MatchFloor:
		bsr.w	ObjectFall
		tst.w	yspeed(a0)
		bmi.s	locret_E150
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	locret_E150
		add.w	d1,yposi(a0)	; match Roller's position with the floor
		subq.b	#2,r_no1(a0)
		move.w	#0,yspeed(a0)

locret_E150:
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Roll_Stop:
		tst.b	objoff_32(a0)
		bmi.s	locret_E188
		move.w	(v_player+xposi).w,d0
		subi.w	#$30,d0
		sub.w	xposi(a0),d0
		bcc.s	locret_E188
		move.b	#0,mstno(a0)
		move.b	#$E,colino(a0)
		clr.w	xspeed(a0)
		move.w	#120,objoff_30(a0)	; set waiting time to 2 seconds
		move.b	#2,r_no1(a0)
		bset	#7,objoff_32(a0)

locret_E188:
		rts
; End of function Roll_Stop

; ---- end _incObj/43 Roller.asm
		include	"_anim/Roller.asm"
arumapat:	include	"_maps/Roller.asm"	; disasm: Map_Roll
