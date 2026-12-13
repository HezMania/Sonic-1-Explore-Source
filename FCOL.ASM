; ===========================================================================
; FCOL.ASM
; Original file date 1991-04-14, ROM range 014D56-015445 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/Sonic AnglePos.asm
; ---------------------------------------------------------------------------
; Subroutine to change Sonic's angle & position as he walks along the floor
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


fcol:	; disasm: Sonic_AnglePos
		btst	#3,cddat(a0)
		beq.s	loc_14602
		moveq	#0,d0
		move.b	d0,(dirstk).w
		move.b	d0,(v_anglebuffer2).w
		rts
; ===========================================================================

loc_14602:
		moveq	#3,d0
		move.b	d0,(dirstk).w
		move.b	d0,(v_anglebuffer2).w
		move.b	direc(a0),d0
		addi.b	#$20,d0
		bpl.s	loc_14624
		move.b	direc(a0),d0
		bpl.s	loc_1461E
		subq.b	#1,d0

loc_1461E:
		addi.b	#$20,d0
		bra.s	loc_14630
; ===========================================================================

loc_14624:
		move.b	direc(a0),d0
		bpl.s	loc_1462C
		addq.b	#1,d0

loc_1462C:
		addi.b	#$1F,d0

loc_14630:
		andi.b	#$C0,d0
		cmpi.b	#$40,d0
		beq.w	Sonic_WalkVertL
		cmpi.b	#$80,d0
		beq.w	Sonic_WalkCeiling
		cmpi.b	#$C0,d0
		beq.w	Sonic_WalkVertR
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprvs(a0),d0
		ext.w	d0
		add.w	d0,d2
		move.b	sprhs(a0),d0
		ext.w	d0
		add.w	d0,d3
		lea	(dirstk).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$D,d5
		bsr.w	scdchk
		move.w	d1,-(sp)
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprvs(a0),d0
		ext.w	d0
		add.w	d0,d2
		move.b	sprhs(a0),d0
		ext.w	d0
		neg.w	d0
		add.w	d0,d3
		lea	(v_anglebuffer2).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$D,d5
		bsr.w	scdchk
		move.w	(sp)+,d0
		bsr.w	Sonic_Angle
		tst.w	d1
		beq.s	locret_146BE
		bpl.s	loc_146C0
		cmpi.w	#-$E,d1
		blt.s	locret_146E6
		add.w	d1,yposi(a0)

locret_146BE:
		rts
; ===========================================================================

loc_146C0:
		cmpi.w	#$E,d1
		bgt.s	loc_146CC

loc_146C6:
		add.w	d1,yposi(a0)
		rts
; ===========================================================================

loc_146CC:
		tst.b	fcolflag(a0)
		bne.s	loc_146C6
		bset	#1,cddat(a0)
		bclr	#5,cddat(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation
		rts
; ===========================================================================

locret_146E6:
		rts
; End of function Sonic_AnglePos

; ===========================================================================
		move.l	xposi(a0),d2
		move.w	xspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		sub.l	d0,d2
		move.l	d2,xposi(a0)
		move.w	#$38,d0
		ext.l	d0
		asl.l	#8,d0
		sub.l	d0,d3
		move.l	d3,yposi(a0)
		rts
; ===========================================================================

locret_1470A:
		rts
; ===========================================================================
		move.l	yposi(a0),d3
		move.w	yspeed(a0),d0
		subi.w	#$38,d0
		move.w	d0,yspeed(a0)
		ext.l	d0
		asl.l	#8,d0
		sub.l	d0,d3
		move.l	d3,yposi(a0)
		rts
		rts
; ===========================================================================
		move.l	xposi(a0),d2
		move.l	yposi(a0),d3
		move.w	xspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		sub.l	d0,d2
		move.w	yspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		sub.l	d0,d3
		move.l	d2,xposi(a0)
		move.l	d3,yposi(a0)
		rts

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's angle as he walks along the floor
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Angle:
		move.b	(v_anglebuffer2).w,d2
		cmp.w	d0,d1
		ble.s	loc_1475E
		move.b	(dirstk).w,d2
		move.w	d0,d1

loc_1475E:
		btst	#0,d2
		bne.s	loc_1476A
		move.b	d2,direc(a0)
		rts
; ===========================================================================

loc_1476A:
		move.b	direc(a0),d2
		addi.b	#$20,d2
		andi.b	#$C0,d2
		move.b	d2,direc(a0)
		rts
; End of function Sonic_Angle

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to walk up a vertical slope/wall to his right
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_WalkVertR:
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprhs(a0),d0
		ext.w	d0
		neg.w	d0
		add.w	d0,d2
		move.b	sprvs(a0),d0
		ext.w	d0
		add.w	d0,d3
		lea	(dirstk).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$D,d5
		bsr.w	scdchk_r
		move.w	d1,-(sp)
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprhs(a0),d0
		ext.w	d0
		add.w	d0,d2
		move.b	sprvs(a0),d0
		ext.w	d0
		add.w	d0,d3
		lea	(v_anglebuffer2).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$D,d5
		bsr.w	scdchk_r
		move.w	(sp)+,d0
		bsr.w	Sonic_Angle
		tst.w	d1
		beq.s	locret_147F0
		bpl.s	loc_147F2
		cmpi.w	#-$E,d1
		blt.w	locret_1470A
		add.w	d1,xposi(a0)

locret_147F0:
		rts
; ===========================================================================

loc_147F2:
		cmpi.w	#$E,d1
		bgt.s	loc_147FE

loc_147F8:
		add.w	d1,xposi(a0)
		rts
; ===========================================================================

loc_147FE:
		tst.b	fcolflag(a0)
		bne.s	loc_147F8
		bset	#1,cddat(a0)
		bclr	#5,cddat(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation
		rts
; End of function Sonic_WalkVertR

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to walk upside-down
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_WalkCeiling:
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprvs(a0),d0
		ext.w	d0
		sub.w	d0,d2
		eori.w	#$F,d2
		move.b	sprhs(a0),d0
		ext.w	d0
		add.w	d0,d3
		lea	(dirstk).w,a4
		movea.w	#-$10,a3
		move.w	#$1000,d6
		moveq	#$D,d5
		bsr.w	scdchk
		move.w	d1,-(sp)
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprvs(a0),d0
		ext.w	d0
		sub.w	d0,d2
		eori.w	#$F,d2
		move.b	sprhs(a0),d0
		ext.w	d0
		sub.w	d0,d3
		lea	(v_anglebuffer2).w,a4
		movea.w	#-$10,a3
		move.w	#$1000,d6
		moveq	#$D,d5
		bsr.w	scdchk
		move.w	(sp)+,d0
		bsr.w	Sonic_Angle
		tst.w	d1
		beq.s	locret_14892
		bpl.s	loc_14894
		cmpi.w	#-$E,d1
		blt.w	locret_146E6
		sub.w	d1,yposi(a0)

locret_14892:
		rts
; ===========================================================================

loc_14894:
		cmpi.w	#$E,d1
		bgt.s	loc_148A0

loc_1489A:
		sub.w	d1,yposi(a0)
		rts
; ===========================================================================

loc_148A0:
		tst.b	fcolflag(a0)
		bne.s	loc_1489A
		bset	#1,cddat(a0)
		bclr	#5,cddat(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation
		rts
; End of function Sonic_WalkCeiling

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to walk up a vertical slope/wall to his left
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_WalkVertL:
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprhs(a0),d0
		ext.w	d0
		sub.w	d0,d2
		move.b	sprvs(a0),d0
		ext.w	d0
		sub.w	d0,d3
		eori.w	#$F,d3
		lea	(dirstk).w,a4
		movea.w	#-$10,a3
		move.w	#$800,d6
		moveq	#$D,d5
		bsr.w	scdchk_r
		move.w	d1,-(sp)
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprhs(a0),d0
		ext.w	d0
		add.w	d0,d2
		move.b	sprvs(a0),d0
		ext.w	d0
		sub.w	d0,d3
		eori.w	#$F,d3
		lea	(v_anglebuffer2).w,a4
		movea.w	#-$10,a3
		move.w	#$800,d6
		moveq	#$D,d5
		bsr.w	scdchk_r
		move.w	(sp)+,d0
		bsr.w	Sonic_Angle
		tst.w	d1
		beq.s	locret_14934
		bpl.s	loc_14936
		cmpi.w	#-$E,d1
		blt.w	locret_1470A
		sub.w	d1,xposi(a0)

locret_14934:
		rts
; ===========================================================================

loc_14936:
		cmpi.w	#$E,d1
		bgt.s	loc_14942

loc_1493C:
		sub.w	d1,xposi(a0)
		rts
; ===========================================================================

loc_14942:
		tst.b	fcolflag(a0)
		bne.s	loc_1493C
		bset	#1,cddat(a0)
		bclr	#5,cddat(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation
		rts
; End of function Sonic_WalkVertL

; ---- end _incObj/Sonic AnglePos.asm

; ---- begin _incObj/sub FindNearestTile.asm
; ---------------------------------------------------------------------------
; Subroutine to find which tile the object is standing on

; input:
;	d2 = y-position of object's bottom edge
;	d3 = x-position of object

; output:
;	a1 = address within 256x256 mappings where object is standing
;	     (refers to a 16x16 tile number)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


FindNearestTile:
		move.w	d2,d0		; get y-pos. of bottom edge of object
		lsr.w	#1,d0
		andi.w	#$380,d0
		move.w	d3,d1		; get x-pos. of object
		lsr.w	#8,d1
		andi.w	#$7F,d1
		add.w	d1,d0		; combine
		moveq	#-1,d1
		lea	(mapwka).w,a1
		move.b	(a1,d0.w),d1	; get 256x256 tile number
		beq.s	.blanktile	; branch if 0 (this causes $FFFFFF00 (v_chunk0collision) to be returned in a1!)
		bmi.s	.specialtile	; branch if >$7F
		subq.b	#1,d1
		ext.w	d1
		ror.w	#7,d1
		move.w	d2,d0
		add.w	d0,d0
		andi.w	#$1E0,d0
		add.w	d0,d1
		move.w	d3,d0
		lsr.w	#3,d0
		andi.w	#$1E,d0
		add.w	d0,d1

.blanktile:
		movea.l	d1,a1
		rts
; ===========================================================================

.specialtile:
		andi.w	#$7F,d1
		btst	#6,actflg(a0) ; is object "behind a loop"?
		beq.s	.treatasnormal	; if not, branch
		addq.w	#1,d1
		cmpi.w	#$29,d1
		bne.s	.treatasnormal
		move.w	#$51,d1

.treatasnormal:
		subq.b	#1,d1
		ror.w	#7,d1
		move.w	d2,d0
		add.w	d0,d0
		andi.w	#$1E0,d0
		add.w	d0,d1
		move.w	d3,d0
		lsr.w	#3,d0
		andi.w	#$1E,d0
		add.w	d0,d1
		movea.l	d1,a1
		rts
; End of function FindNearestTile

; ---- end _incObj/sub FindNearestTile.asm
; ---- begin _incObj/sub FindFloor.asm
; ---------------------------------------------------------------------------
; Subroutine to find the floor

; input:
;	d2 = y-position of object's bottom edge
;	d3 = x-position of object
;	d5 = bit to test for solidness

; output:
;	d1 = distance to the floor
;	a1 = address within 256x256 mappings where object is standing
;	     (refers to a 16x16 tile number)
;	(a4) = floor angle
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [FCOL.ASM:425] ブロックのｓｃｄチェックサブルーチン
;     “Block scd-check subroutine”
scdchk:	; disasm: FindFloor
		bsr.s	FindNearestTile
		move.w	(a1),d0		; get value for solidness, orientation and 16x16 tile number
		move.w	d0,d4
		andi.w	#$7FF,d0
		beq.s	.isblank	; branch if tile is blank
		btst	d5,d4		; is the tile solid?
		bne.s	.issolid	; if yes, branch

.isblank:
		add.w	a3,d2
		bsr.w	FindFloor2	; try tile below the nearest
		sub.w	a3,d2
		addi.w	#$10,d1		; return distance to floor
		rts
; ===========================================================================

.issolid:
		movea.l	(scdadr).w,a2
		move.b	(a2,d0.w),d0	; get collision block number
		andi.w	#$FF,d0
		beq.s	.isblank	; branch if 0
		lea	(scddirtbl).l,a2
		move.b	(a2,d0.w),(a4)	; get collision angle value
		lsl.w	#4,d0
		move.w	d3,d1		; get x-pos. of object
		btst	#$B,d4		; is block flipped horizontally?
		beq.s	.noflip		; if not, branch
		not.w	d1
		neg.b	(a4)

.noflip:
		btst	#$C,d4		; is block flipped vertically?
		beq.s	.noflip2	; if not, branch
		addi.b	#$40,(a4)
		neg.b	(a4)
		subi.b	#$40,(a4)

.noflip2:
		andi.w	#$F,d1
		add.w	d0,d1		; (block num. * $10) + x-pos. = place in array
		lea	(scdtbl).l,a2
		move.b	(a2,d1.w),d0	; get collision height
		ext.w	d0
		eor.w	d6,d4
		btst	#$C,d4		; is block flipped vertically?
		beq.s	.noflip3	; if not, branch
		neg.w	d0

.noflip3:
		tst.w	d0
		beq.s	.isblank	; branch if height is 0
		bmi.s	.negfloor	; branch if height is negative
		cmpi.b	#$10,d0
		beq.s	.maxfloor	; branch if height is $10 (max)
		move.w	d2,d1		; get y-pos. of object
		andi.w	#$F,d1
		add.w	d1,d0
		move.w	#$F,d1
		sub.w	d0,d1		; return distance to floor
		rts
; ===========================================================================

.negfloor:
		move.w	d2,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	.isblank

.maxfloor:
		sub.w	a3,d2
		bsr.w	FindFloor2	; try tile above the nearest
		add.w	a3,d2
		subi.w	#$10,d1		; return distance to floor
		rts
; End of function FindFloor


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


FindFloor2:
		bsr.w	FindNearestTile
		move.w	(a1),d0
		move.w	d0,d4
		andi.w	#$7FF,d0
		beq.s	.isblank2
		btst	d5,d4
		bne.s	.issolid

.isblank2:
		move.w	#$F,d1
		move.w	d2,d0
		andi.w	#$F,d0
		sub.w	d0,d1
		rts
; ===========================================================================

.issolid:
		movea.l	(scdadr).w,a2
		move.b	(a2,d0.w),d0
		andi.w	#$FF,d0
		beq.s	.isblank2
		lea	(scddirtbl).l,a2
		move.b	(a2,d0.w),(a4)
		lsl.w	#4,d0
		move.w	d3,d1
		btst	#$B,d4
		beq.s	.noflip
		not.w	d1
		neg.b	(a4)

.noflip:
		btst	#$C,d4
		beq.s	.noflip2
		addi.b	#$40,(a4)
		neg.b	(a4)
		subi.b	#$40,(a4)

.noflip2:
		andi.w	#$F,d1
		add.w	d0,d1
		lea	(scdtbl).l,a2
		move.b	(a2,d1.w),d0
		ext.w	d0
		eor.w	d6,d4
		btst	#$C,d4
		beq.s	.noflip3
		neg.w	d0

.noflip3:
		tst.w	d0
		beq.s	.isblank2
		bmi.s	.negfloor
		move.w	d2,d1
		andi.w	#$F,d1
		add.w	d1,d0
		move.w	#$F,d1
		sub.w	d0,d1
		rts
; ===========================================================================

.negfloor:
		move.w	d2,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	.isblank2
		not.w	d1
		rts
; End of function FindFloor2

; ---- end _incObj/sub FindFloor.asm
; ---- begin _incObj/sub FindWall.asm
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [FCOL.ASM:560] ブロックのｓｃｄチェックサブルーチン（９０度回転版）
;     “Block scd-check subroutine (90°-rotated version)”
scdchk_r:	; disasm: FindWall
		bsr.w	FindNearestTile
		move.w	(a1),d0
		move.w	d0,d4
		andi.w	#$7FF,d0
		beq.s	loc_14B1E
		btst	d5,d4
		bne.s	loc_14B2C

loc_14B1E:
		add.w	a3,d3
		bsr.w	FindWall2
		sub.w	a3,d3
		addi.w	#$10,d1
		rts
; ===========================================================================

loc_14B2C:
		movea.l	(scdadr).w,a2
		move.b	(a2,d0.w),d0
		andi.w	#$FF,d0
		beq.s	loc_14B1E
		lea	(scddirtbl).l,a2
		move.b	(a2,d0.w),(a4)
		lsl.w	#4,d0
		move.w	d2,d1
		btst	#$C,d4
		beq.s	loc_14B5A
		not.w	d1
		addi.b	#$40,(a4)
		neg.b	(a4)
		subi.b	#$40,(a4)

loc_14B5A:
		btst	#$B,d4
		beq.s	loc_14B62
		neg.b	(a4)

loc_14B62:
		andi.w	#$F,d1
		add.w	d0,d1
		lea	(scdtblwk2).l,a2
		move.b	(a2,d1.w),d0
		ext.w	d0
		eor.w	d6,d4
		btst	#$B,d4
		beq.s	loc_14B7E
		neg.w	d0

loc_14B7E:
		tst.w	d0
		beq.s	loc_14B1E
		bmi.s	loc_14B9A
		cmpi.b	#$10,d0
		beq.s	loc_14BA6
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		move.w	#$F,d1
		sub.w	d0,d1
		rts
; ===========================================================================

loc_14B9A:
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	loc_14B1E

loc_14BA6:
		sub.w	a3,d3
		bsr.w	FindWall2
		add.w	a3,d3
		subi.w	#$10,d1
		rts
; End of function FindWall


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


FindWall2:
		bsr.w	FindNearestTile
		move.w	(a1),d0
		move.w	d0,d4
		andi.w	#$7FF,d0
		beq.s	loc_14BC6
		btst	d5,d4
		bne.s	loc_14BD4

loc_14BC6:
		move.w	#$F,d1
		move.w	d3,d0
		andi.w	#$F,d0
		sub.w	d0,d1
		rts
; ===========================================================================

loc_14BD4:
		movea.l	(scdadr).w,a2
		move.b	(a2,d0.w),d0
		andi.w	#$FF,d0
		beq.s	loc_14BC6
		lea	(scddirtbl).l,a2
		move.b	(a2,d0.w),(a4)
		lsl.w	#4,d0
		move.w	d2,d1
		btst	#$C,d4
		beq.s	loc_14C02
		not.w	d1
		addi.b	#$40,(a4)
		neg.b	(a4)
		subi.b	#$40,(a4)

loc_14C02:
		btst	#$B,d4
		beq.s	loc_14C0A
		neg.b	(a4)

loc_14C0A:
		andi.w	#$F,d1
		add.w	d0,d1
		lea	(scdtblwk2).l,a2
		move.b	(a2,d1.w),d0
		ext.w	d0
		eor.w	d6,d4
		btst	#$B,d4
		beq.s	loc_14C26
		neg.w	d0

loc_14C26:
		tst.w	d0
		beq.s	loc_14BC6
		bmi.s	loc_14C3C
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		move.w	#$F,d1
		sub.w	d0,d1
		rts
; ===========================================================================

loc_14C3C:
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	loc_14BC6
		not.w	d1
		rts
; End of function FindWall2

; ---- end _incObj/sub FindWall.asm

; ---------------------------------------------------------------------------
; This subroutine takes 'raw' bitmap-like collision block data as input and
; converts it into the proper collision arrays (ColArray and ColArray2).
; Pointers to said raw data are dummied out.
; Curiously, an example of the original 'raw' data that this was intended
; to process can be found in the J2ME version, in a file called 'blkcol.bct'.
; ---------------------------------------------------------------------------

RawColBlocks		equ scdtbl
ConvRowColBlocks	equ scdtbl

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [FCOL.ASM:690] 　ｓｃｄを９０度回転させたデータの作成
;     “Creation of the 90°-rotated scd data”
scdcnv:	; disasm: ConvertCollisionArray
		rts
; ---------------------------------------------------------------------------
		; The raw format stores the collision data column by column for the normal collision array.
		; This makes a copy of the data, but stored row by row, for the rotated collision array.
		lea	(RawColBlocks).l,a1	; Source location of raw collision block data
		lea	(ConvRowColBlocks).l,a2	; Destinatation location for row-converted collision block data

		move.w	#$100-1,d3		; Number of blocks in collision data

.blockLoop:
		moveq	#16,d5			; Start on the 16th bit (the leftmost pixel)

		move.w	#16-1,d2		; Width of a block in pixels

.columnLoop:
		moveq	#0,d4

		move.w	#16-1,d1		; Height of a block in pixels

.rowLoop:
		move.w	(a1)+,d0		; Get row of collision bits
		lsr.l	d5,d0			; Push the selected bit of this row into the 'eXtend' flag
		addx.w	d4,d4			; Shift d4 to the left, and insert the selected bit into bit 0
		dbf	d1,.rowLoop		; Loop for each row of pixels in a block

		move.w	d4,(a2)+		; Store column of collision bits
		suba.w	#2*16,a1		; Back to the start of the block
		subq.w	#1,d5			; Get next bit in the row
		dbf	d2,.columnLoop		; Loop for each column of pixels in a block

		adda.w	#2*16,a1		; Next block
		dbf	d3,.blockLoop		; Loop for each block in the raw collision block data

		; This then converts the collision data into the final collision arrays
		lea	(ConvRowColBlocks).l,a1
		lea	(scdtblwk2).l,a2	; Convert the row-converted collision block data into final rotated collision array
		bsr.s	.convertArray
		lea	(RawColBlocks).l,a1
		lea	(scdtbl).l,a2	; Convert the raw collision block data into final normal collision array


.convertArray:
		move.w	#$1000-1,d3		; Size of the collision array

.processLoop:
		moveq	#0,d2
		move.w	#$F,d1
		move.w	(a1)+,d0		; Get current column of collision pixels
		beq.s	.noCollision		; Branch if there's no collision in this column
		bmi.s	.topPixelSolid		; Branch if top pixel of collision is solid

	; Here we count, starting from the bottom, how many pixels tall
	; the collision in this column is.
.processColumnLoop1:
		lsr.w	#1,d0
		bhs.s	.pixelNotSolid1
		addq.b	#1,d2

.pixelNotSolid1:
		dbf	d1,.processColumnLoop1

		bra.s	.columnProcessed
; ===========================================================================

.topPixelSolid:
		cmpi.w	#$FFFF,d0		; Is entire column solid?
		beq.s	.entireColumnSolid	; Branch if so

	; Here we count, starting from the top, how many pixels tall
	; the collision in this column is (the resulting number is negative).
.processColumnLoop2:
		lsl.w	#1,d0
		bhs.s	.pixelNotSolid2
		subq.b	#1,d2

.pixelNotSolid2:
		dbf	d1,.processColumnLoop2

		bra.s	.columnProcessed
; ===========================================================================

.entireColumnSolid:
		move.w	#$10,d0

.noCollision:
		move.w	d0,d2

.columnProcessed:
		move.b	d2,(a2)+		; Store column collision height
		dbf	d3,.processLoop

		rts
