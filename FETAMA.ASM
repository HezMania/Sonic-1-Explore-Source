; ===========================================================================
; FETAMA.ASM
; Original file date 1991-04-04, ROM range 01104A-0111A5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/58 Big Spiked Ball.asm
; ---------------------------------------------------------------------------
; Object 58 - giant spiked balls (SYZ)
; ---------------------------------------------------------------------------

fetama:	; disasm: BigSpikeBall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BBall_Index(pc,d0.w),d1
		jmp	BBall_Index(pc,d1.w)
; ===========================================================================
BBall_Index:	dc.w BBall_Main-BBall_Index
		dc.w BBall_Move-BBall_Index

bball_origX = objoff_3A		; original x-axis position
bball_origY = objoff_38		; original y-axis position
bball_radius = objoff_3C	; radius of circle
bball_speed = objoff_3E		; speed
; ===========================================================================

BBall_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#fetamapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SYZ_Big_Spikeball,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$18,sprhsize(a0)
		move.w	xposi(a0),bball_origX(a0)
		move.w	yposi(a0),bball_origY(a0)
		move.b	#$86,colino(a0)
		move.b	userflag(a0),d1 ; get object type
		andi.b	#$F0,d1		; read only the 1st digit
		ext.w	d1
		asl.w	#3,d1		; multiply by 8
		move.w	d1,bball_speed(a0) ; set object speed
		move.b	cddat(a0),d0
		ror.b	#2,d0
		andi.b	#$C0,d0
		move.b	d0,direc(a0)
		move.b	#$50,bball_radius(a0) ; set radius of circle motion

BBall_Move:	; Routine 2
		moveq	#0,d0
		move.b	userflag(a0),d0 ; get object type
		andi.w	#7,d0		; read only the 2nd digit
		add.w	d0,d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		out_of_range.w	frameout,bball_origX(a0)
		bra.w	actionsub
; ===========================================================================
.index:		dc.w .type00-.index
		dc.w .type01-.index
		dc.w .type02-.index
		dc.w .type03-.index
; ===========================================================================

.type00:
		rts
; ===========================================================================

.type01:
		move.w	#$60,d1
		moveq	#0,d0
		move.b	(sysdirflag+$E).w,d0
		btst	#0,cddat(a0)
		beq.s	.noflip1
		neg.w	d0
		add.w	d1,d0

.noflip1:
		move.w	bball_origX(a0),d1
		sub.w	d0,d1
		move.w	d1,xposi(a0)	; move object horizontally
		rts
; ===========================================================================

.type02:
		move.w	#$60,d1
		moveq	#0,d0
		move.b	(sysdirflag+$E).w,d0
		btst	#0,cddat(a0)
		beq.s	.noflip2
		neg.w	d0
		addi.w	#$80,d0

.noflip2:
		move.w	bball_origY(a0),d1
		sub.w	d0,d1
		move.w	d1,yposi(a0)	; move object vertically
		rts
; ===========================================================================

.type03:
		move.w	bball_speed(a0),d0
		add.w	d0,direc(a0)
		move.b	direc(a0),d0
		jsr	(sinset).l
		move.w	bball_origY(a0),d2
		move.w	bball_origX(a0),d3
		moveq	#0,d4
		move.b	bball_radius(a0),d4
		move.l	d4,d5
		muls.w	d0,d4
		asr.l	#8,d4
		muls.w	d1,d5
		asr.l	#8,d5
		add.w	d2,d4
		add.w	d3,d5
		move.w	d4,yposi(a0)	; move object circularly
		move.w	d5,xposi(a0)
		rts

; ---- end _incObj/58 Big Spiked Ball.asm
fetamapat:	include	"_maps/Big Spiked Ball.asm"	; disasm: Map_BBall
; ---- begin _incObj/59 SLZ Elevators.asm
; ---------------------------------------------------------------------------
; Object 59 - platforms that move when you stand on them (SLZ)
; ---------------------------------------------------------------------------

elev_origX = objoff_32		; original x-axis position
elev_origY = objoff_30		; original y-axis position
elev_dist = objoff_3C		; distance to move (2 bytes)
