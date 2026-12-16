; ===========================================================================
; HEGBNK.ASM
; ROM range 071354-07FFFF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

		; SoundDriver starts at $71990 in all revisions, which amounts
		; to $62A bytes of padding for rev00 and $63C for rev01/rev02.
		; It appears to be placed in such a way that the sound driver
		; ends right on the $80000 mark in the ROM in all revisions.
		; From a technical standpoint, this padding serves no purpose.
	; Use the gap before the driver for long-addressed resources.
	if CB_RollingBall
		include	"BALL.ASM"
	endif
	if CB_WalkingHog
; BUTA.ASM post-end reconstruction. Reuse two standing poses and turn
; after each patrol. Stop short of an edge or a step taller than 4 px.
buta_walk:
		moveq	#-$40,d0
		btst	#0,cddat(a0)
		beq.s	.left
		neg.w	d0
.left:
		move.w	d0,xspeed(a0)
		move.l	xposi(a0),-(sp)
		jsr	(speedset2).l
		jsr	(emycol_d).l
		cmpi.w	#4,d1
		bgt.s	.turn
		cmpi.w	#-4,d1
		blt.s	.turn
		addq.l	#4,sp
		add.w	d1,yposi(a0)
	if CB_HogCycle
		move.b	buta_time+1(a0),d0
	else
		move.b	buta_time(a0),d0
	endif
		lsr.b	#2,d0
		andi.b	#2,d0
		move.b	d0,patno(a0)
	if CB_HogCycle
		subq.w	#1,buta_time(a0)
		bpl.s	.display
		bra.s	.wait
.turn:
		move.l	(sp)+,xposi(a0)
.wait:
		clr.w	xspeed(a0)
		clr.b	objoff_33(a0)
		clr.b	hog_launchflag(a0)
		clr.b	patcnt(a0)
		move.w	#16*4*4-1,buta_time(a0)
	else
		subq.b	#1,buta_time(a0)
		bne.s	.display
		bra.s	.flip
.turn:
		move.l	(sp)+,xposi(a0)
		clr.b	buta_time(a0)
.flip:
		bchg	#0,cddat(a0)
	endif
		clr.b	pattim(a0)
.display:
		jmp	(frameoutchk).l
	endif
	if Revision<>0
		if CB_DrownSprite
mogakicg:	binclude	"artnem/Unused - LZ Sonic.nem" ; Sonic holding his breath [disasm: Nem_LzSonic]
		even
		endif
		if CB_ProtoRingWarp
backtocg:	binclude	"artnem/Unused - SStage Flash.nem" ; entry to special stage flash [disasm: Nem_Warp]
		even
		endif
	endif
	if PaddingOptimization=0
		if * < $71990
			org	$71990
		endif
	endif

SoundDriver:	include "s1.sounddriver.asm"

	if CB_TestStages
		include	"sslayout/CodeBook.asm"
	endif

	if Pass3
		include "PASS3.ASM"
	endif
	if Pass4
		include "PASS4.ASM"
	endif
	if Pass5
		include "PASS5.ASM"
	endif
; end of 'ROM'
		even
EndOfRom:
swbuffer = EndOfRom	; demo recorder destination in the linked source

		END

