; ===========================================================================
; DIRCOL.ASM
; Original file date 1991-04-27, ROM range 015446-015801 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; End of function ConvertCollisionArray


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


dircol:	; disasm: Sonic_WalkSpeed
dircolm = dircol
		move.l	xposi(a0),d3
		move.l	yposi(a0),d2
		move.w	xspeed(a0),d1
		ext.l	d1
		asl.l	#8,d1
		add.l	d1,d3
		move.w	yspeed(a0),d1
		ext.l	d1
		asl.l	#8,d1
		add.l	d1,d2
		swap	d2
		swap	d3
		move.b	d0,(dirstk).w
		move.b	d0,(v_anglebuffer2).w
		move.b	d0,d1
		addi.b	#$20,d0
		bpl.s	loc_14D1A
		move.b	d1,d0
		bpl.s	loc_14D14
		subq.b	#1,d0

loc_14D14:
		addi.b	#$20,d0
		bra.s	loc_14D24
; ===========================================================================

loc_14D1A:
		move.b	d1,d0
		bpl.s	loc_14D20
		addq.b	#1,d0

loc_14D20:
		addi.b	#$1F,d0

loc_14D24:
		andi.b	#$C0,d0
		beq.w	loc_14DF0
		cmpi.b	#$80,d0
		beq.w	loc_14F7C
		andi.b	#$38,d1
		bne.s	loc_14D3C
		addq.w	#8,d2

loc_14D3C:
		cmpi.b	#$40,d0
		beq.w	loc_1504A
		bra.w	loc_14EBC

; End of function Sonic_WalkSpeed


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


dircol2:	; disasm: sub_14D48
		move.b	d0,(dirstk).w
		move.b	d0,(v_anglebuffer2).w
		addi.b	#$20,d0
		andi.b	#$C0,d0
		cmpi.b	#$40,d0
		beq.w	loc_14FD6
		cmpi.b	#$80,d0
		beq.w	dircol_u
		cmpi.b	#$C0,d0
		beq.w	sub_14E50

; End of function sub_14D48

; ---------------------------------------------------------------------------
; Subroutine to make Sonic land on the floor after jumping
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


dircol_d:	; disasm: Sonic_HitFloor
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
		sub.w	d0,d3
		lea	(v_anglebuffer2).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$D,d5
		bsr.w	scdchk
		move.w	(sp)+,d0
		move.b	#0,d2

loc_14DD0:
		move.b	(v_anglebuffer2).w,d3
		cmp.w	d0,d1
		ble.s	loc_14DDE
		move.b	(dirstk).w,d3
		exg.l	d0,d1

loc_14DDE:
		btst	#0,d3
		beq.s	locret_14DE6
		move.b	d2,d3

locret_14DE6:
		rts

; End of function Sonic_HitFloor

; ===========================================================================
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3

loc_14DF0:
		addi.w	#$A,d2
		lea	(dirstk).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$E,d5
		bsr.w	scdchk
		move.b	#0,d2

loc_14E0A:
		move.b	(dirstk).w,d3
		btst	#0,d3
		beq.s	locret_14E16
		move.b	d2,d3

locret_14E16:
		rts

; ---- begin _incObj/sub ObjFloorDist.asm
; ---------------------------------------------------------------------------
; Subroutine to find the distance of an object to the floor

; input:
;	d3 = x-pos. of object (ObjFloorDist2 only)

; output:
;	d1 = distance to the floor
;	d3 = floor angle
;	a1 = address within 256x256 mappings where object is standing
;	     (refers to a 16x16 tile number)
;	(a4) = floor angle
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


emycol_d:	; disasm: ObjFloorDist
		move.w	xposi(a0),d3


emycol_d2:	; disasm: ObjFloorDist2
		move.w	yposi(a0),d2
		moveq	#0,d0
		move.b	sprvs(a0),d0
		ext.w	d0
		add.w	d0,d2
		lea	(dirstk).w,a4
		move.b	#0,(a4)
		movea.w	#$10,a3		; height of a 16x16 tile
		move.w	#0,d6
		moveq	#$D,d5		; bit to test for solidness
		bsr.w	scdchk
		move.b	(dirstk).w,d3
		btst	#0,d3
		beq.s	locret_14E4E
		move.b	#0,d3

locret_14E4E:
		rts

; End of function ObjFloorDist2

; ---- end _incObj/sub ObjFloorDist.asm


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sub_14E50:
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprhs(a0),d0
		ext.w	d0
		sub.w	d0,d2
		move.b	sprvs(a0),d0
		ext.w	d0
		add.w	d0,d3
		lea	(dirstk).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$E,d5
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
		moveq	#$E,d5
		bsr.w	scdchk_r
		move.w	(sp)+,d0
		move.b	#-$40,d2
		bra.w	loc_14DD0

; End of function sub_14E50


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


dircol_r2:	; disasm: sub_14EB4
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3

loc_14EBC:
		addi.w	#$A,d3
		lea	(dirstk).w,a4
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$E,d5
		bsr.w	scdchk_r
		move.b	#-$40,d2
		bra.w	loc_14E0A

; End of function sub_14EB4

; ---------------------------------------------------------------------------
; Subroutine to detect when an object hits a wall to its right
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


emycol_r:	; disasm: ObjHitWallRight
		add.w	xposi(a0),d3
		move.w	yposi(a0),d2
		lea	(dirstk).w,a4
		move.b	#0,(a4)
		movea.w	#$10,a3
		move.w	#0,d6
		moveq	#$E,d5
		bsr.w	scdchk_r
		move.b	(dirstk).w,d3
		btst	#0,d3
		beq.s	locret_14F06
		move.b	#-$40,d3

locret_14F06:
		rts

; End of function ObjHitWallRight

; ---------------------------------------------------------------------------
; Subroutine preventing Sonic from running on walls and ceilings when he
; touches them
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


dircol_u:	; disasm: Sonic_DontRunOnWalls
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
		moveq	#$E,d5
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
		moveq	#$E,d5
		bsr.w	scdchk
		move.w	(sp)+,d0
		move.b	#-$80,d2
		bra.w	loc_14DD0
; End of function Sonic_DontRunOnWalls

; ===========================================================================
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3

loc_14F7C:
		subi.w	#$A,d2
		eori.w	#$F,d2
		lea	(dirstk).w,a4
		movea.w	#-$10,a3
		move.w	#$1000,d6
		moveq	#$E,d5
		bsr.w	scdchk
		move.b	#-$80,d2
		bra.w	loc_14E0A

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


emycol_u:	; disasm: ObjHitCeiling
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		moveq	#0,d0
		move.b	sprvs(a0),d0
		ext.w	d0
		sub.w	d0,d2
		eori.w	#$F,d2
		lea	(dirstk).w,a4
		movea.w	#-$10,a3
		move.w	#$1000,d6
		moveq	#$E,d5
		bsr.w	scdchk
		move.b	(dirstk).w,d3
		btst	#0,d3
		beq.s	locret_14FD4
		move.b	#-$80,d3

locret_14FD4:
		rts
; End of function ObjHitCeiling

; ===========================================================================

loc_14FD6:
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
		moveq	#$E,d5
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
		moveq	#$E,d5
		bsr.w	scdchk_r
		move.w	(sp)+,d0
		move.b	#$40,d2
		bra.w	loc_14DD0

; ---------------------------------------------------------------------------
; Subroutine to stop Sonic when he jumps at a wall
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


dircol_l2:	; disasm: Sonic_HitWall
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3

loc_1504A:
		subi.w	#$A,d3
		eori.w	#$F,d3
		lea	(dirstk).w,a4
		movea.w	#-$10,a3
		move.w	#$800,d6
		moveq	#$E,d5
		bsr.w	scdchk_r
		move.b	#$40,d2
		bra.w	loc_14E0A
; End of function Sonic_HitWall

; ---------------------------------------------------------------------------
; Subroutine to detect when an object hits a wall to its left
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


emycol_l:	; disasm: ObjHitWallLeft
		add.w	xposi(a0),d3
		move.w	yposi(a0),d2
		; Engine bug: colliding with left walls is erratic with this function.
		; The cause is this: a missing instruction to flip collision on the found
		; 16x16 block; this one:
		;eori.w	#$F,d3
		lea	(dirstk).w,a4
		move.b	#0,(a4)
		movea.w	#-$10,a3
		move.w	#$800,d6
		moveq	#$E,d5
		bsr.w	scdchk_r
		move.b	(dirstk).w,d3
		btst	#0,d3
		beq.s	locret_15098
		move.b	#$40,d3

locret_15098:
		rts
