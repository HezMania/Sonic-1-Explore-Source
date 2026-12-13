; ===========================================================================
; TEKYU.ASM
; Original file date 1991-03-21, ROM range 010E56-011049 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/57 Spiked Ball and Chain.asm
; ---------------------------------------------------------------------------
; Object 57 - spiked balls (SYZ, LZ)
; ---------------------------------------------------------------------------

tekyu:	; disasm: SpikeBall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	SBall_Index(pc,d0.w),d1
		jmp	SBall_Index(pc,d1.w)
; ===========================================================================
SBall_Index:	dc.w SBall_Main-SBall_Index
		dc.w SBall_Move-SBall_Index
		dc.w SBall_Display-SBall_Index

sball_childs = objoff_29	; number of child objects (1 byte)
		; $30-$37	; object RAM numbers of childs (1 byte each)
sball_origX = objoff_3A		; centre x-axis position (2 bytes)
sball_origY = objoff_38		; centre y-axis position (2 bytes)
sball_radius = objoff_3C	; radius (1 byte)
sball_speed = objoff_3E		; rate of spin (2 bytes)
; ===========================================================================

SBall_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_SBall,patbase(a0)
		move.w	#make_art_tile(ArtTile_SYZ_Spikeball_Chain,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.w	xposi(a0),sball_origX(a0)
		move.w	yposi(a0),sball_origY(a0)
		move.b	#$98,colino(a0) ; SYZ specific code (chain hurts Sonic)
		cmpi.b	#id_LZ,(stageno).w ; check if level is LZ
		bne.s	.notlz

		move.b	#0,colino(a0) ; LZ specific code (chain doesn't hurt)
		move.w	#make_art_tile(ArtTile_LZ_Spikeball_Chain,0,0),sproffset(a0)
		move.l	#Map_SBall2,patbase(a0)

.notlz:
		move.b	userflag(a0),d1 ; get object type
		andi.b	#$F0,d1		; read only the 1st digit
		ext.w	d1
		asl.w	#3,d1		; multiply by 8
		move.w	d1,sball_speed(a0) ; set object twirl speed
		move.b	cddat(a0),d0
		ror.b	#2,d0
		andi.b	#$C0,d0
		move.b	d0,direc(a0)
		lea	sball_childs(a0),a2
		move.b	userflag(a0),d1 ; get object type
		andi.w	#7,d1		; read only the 2nd digit
		move.b	#0,(a2)+
		move.w	d1,d3
		lsl.w	#4,d3
		move.b	d3,sball_radius(a0)
		subq.w	#1,d1		; set chain length (type-1)
		bcs.s	.fail
		btst	#3,userflag(a0)
		beq.s	.makechain
		subq.w	#1,d1
		bcs.s	.fail

.makechain:
	if FixBugs
		; If an object is allocated before the parent object, then
		; when the child is deleted, it will have already been queued
		; for display, which is a display-and-delete bug.
		bsr.w	actwkchk2
	else
		bsr.w	actwkchk
	endif
		bne.s	.fail
		addq.b	#1,sball_childs(a0) ; increment child object counter
		move.w	a1,d5		; get child object RAM address
		subi.w	#playerwk&$FFFF,d5 ; subtract base address
		lsr.w	#object_size_bits,d5		; divide by $40
		andi.w	#$7F,d5
		move.b	d5,(a2)+	; copy child RAM number
		move.b	#4,r_no0(a1)
		_move.b	actno(a0),actno(a1)
		move.l	patbase(a0),patbase(a1)
		move.w	sproffset(a0),sproffset(a1)
		move.b	actflg(a0),actflg(a1)
		move.b	sprpri(a0),sprpri(a1)
		move.b	sprhsize(a0),sprhsize(a1)
		move.b	colino(a0),colino(a1)
		subi.b	#$10,d3
		move.b	d3,sball_radius(a1)
		cmpi.b	#id_LZ,(stageno).w ; check if level is LZ
		bne.s	.notlzagain

		tst.b	d3
		bne.s	.notlzagain
		move.b	#2,patno(a1)	; use different frame for LZ chain

.notlzagain:
		dbf	d1,.makechain ; repeat for length of chain

.fail:
		move.w	a0,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		cmpi.b	#id_LZ,(stageno).w ; check if level is LZ
		bne.s	SBall_Move

		move.b	#$8B,colino(a0) ; if yes, make last spikeball larger
		move.b	#1,patno(a0)	; use different frame

SBall_Move:	; Routine 2
		bsr.w	.movesub
		bra.w	.chkdel
; ===========================================================================

.movesub:
		move.w	sball_speed(a0),d0
		add.w	d0,direc(a0)
		move.b	direc(a0),d0
		jsr	(sinset).l
		move.w	sball_origY(a0),d2
		move.w	sball_origX(a0),d3
		lea	sball_childs(a0),a2
		moveq	#0,d6
		move.b	(a2)+,d6

.loop:
		moveq	#0,d4
		move.b	(a2)+,d4
		lsl.w	#object_size_bits,d4
		addi.l	#playerwk&$FFFFFF,d4
		movea.l	d4,a1
		moveq	#0,d4
		move.b	sball_radius(a1),d4
		move.l	d4,d5
		muls.w	d0,d4
		asr.l	#8,d4
		muls.w	d1,d5
		asr.l	#8,d5
		add.w	d2,d4
		add.w	d3,d5
		move.w	d4,yposi(a1)
		move.w	d5,xposi(a1)
		dbf	d6,.loop
		rts
; ===========================================================================

.chkdel:
		out_of_range.w	.delete,sball_origX(a0)
		bra.w	actionsub
; ===========================================================================

.delete:
		moveq	#0,d2
		lea	sball_childs(a0),a2
		move.b	(a2)+,d2

.deleteloop:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1
		bsr.w	frameout2
		dbf	d2,.deleteloop ; delete all pieces of chain

		rts
; ===========================================================================

SBall_Display:	; Routine 4
		bra.w	actionsub

; ---- end _incObj/57 Spiked Ball and Chain.asm
Map_SBall:	include	"_maps/Spiked Ball and Chain (SYZ).asm"
Map_SBall2:	include	"_maps/Spiked Ball and Chain (LZ).asm"
