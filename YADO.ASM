; ===========================================================================
; YADO.ASM
; Original file date 1991-02-21, ROM range 00FEC6-010061 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; End of function Yad_ChkWall

; ===========================================================================
; ---------------------------------------------------------------------------
; Object 50 - Yadrin enemy (SYZ)
; ---------------------------------------------------------------------------

yado:	; disasm: Yadrin
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Yad_Index(pc,d0.w),d1
		jmp	Yad_Index(pc,d1.w)
; ===========================================================================
Yad_Index:	dc.w Yad_Main-Yad_Index
		dc.w Yad_Action-Yad_Index

yad_timedelay = objoff_30
; ===========================================================================

Yad_Main:	; Routine 0
		move.l	#yadopat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Yadrin,1,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$14,sprhsize(a0)
		move.b	#$11,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.b	#$CC,colino(a0)
		bsr.w	ObjectFall
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	locret_F89E
		add.w	d1,yposi(a0)	; match object's position with the floor
		move.w	#0,yspeed(a0)
		addq.b	#2,r_no0(a0)
		bchg	#0,cddat(a0)

locret_F89E:
		rts
; ===========================================================================

Yad_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	Yad_Index2(pc,d0.w),d1
		jsr	Yad_Index2(pc,d1.w)
		lea	(Ani_Yad).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
Yad_Index2:	dc.w Yad_Move-Yad_Index2
		dc.w Yad_FixToFloor-Yad_Index2
; ===========================================================================

Yad_Move:
		subq.w	#1,yad_timedelay(a0) ; subtract 1 from pause time
		bpl.s	locret_F8E2	; if time remains, branch
		addq.b	#2,r_no1(a0)
		move.w	#-$100,xspeed(a0) ; move object
		move.b	#1,mstno(a0)
		bchg	#0,cddat(a0)
		bne.s	locret_F8E2
		neg.w	xspeed(a0)	; change direction

locret_F8E2:
		rts
; ===========================================================================

Yad_FixToFloor:
		bsr.w	speedset2
		bsr.w	emycol_d
		cmpi.w	#-8,d1
		blt.s	Yad_Pause
		cmpi.w	#$C,d1
		bge.s	Yad_Pause
		add.w	d1,yposi(a0)	; match object's position to the floor
		bsr.w	kabecolchk
		bne.s	Yad_Pause
		rts
; ===========================================================================

Yad_Pause:
		subq.b	#2,r_no1(a0)
		move.w	#59,yad_timedelay(a0) ; set pause time to 1 second
		move.w	#0,xspeed(a0)
		move.b	#0,mstno(a0)
		rts

; ---- end _incObj/50 Yadrin.asm
		include	"_anim/Yadrin.asm"
yadopat:	include	"_maps/Yadrin.asm"	; disasm: Map_Yad
