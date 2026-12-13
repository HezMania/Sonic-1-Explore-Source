; ===========================================================================
; ENDDEMO.ASM
; Original file date 1991-04-30, ROM range 0057D2-005ECB (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ===========================================================================
; ---------------------------------------------------------------------------
; Credits ending sequence
; ---------------------------------------------------------------------------

enddemo:	; disasm: GM_Credits
		bsr.w	divdevwkclr
		bsr.w	fadeout
		lea	(vdp_control_port).l,a6
		move.w	#$8004,(a6)		; 8-colour mode
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$9001,(a6)		; 64-cell hscroll size
		move.w	#$9200,(a6)		; window vertical position
		move.w	#$8B03,(a6)		; line scroll mode
		move.w	#$8720,(a6)		; set background colour (line 3; colour 0)
		clr.b	(waterflag).w
		bsr.w	scrinit

		clearRAM playerwk

		locVRAM	ArtTile_Credits_Font*tile_size
		lea	(staffcg).l,a0 ; load credits alphabet patterns
		bsr.w	bitdev

		clearRAM colorwk2

		moveq	#palid_Sonic,d0
		bsr.w	colorset	; load Sonic's palette
		move.b	#staff_act,(v_credits).w ; load credits object
		jsr	(action).l
		jsr	(patset).l
		bsr.w	EndingDemoLoad
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.w	#4,d0
		lea	(mapinittbl).l,a2
		lea	(a2,d0.w),a2
		moveq	#0,d0
		move.b	(a2),d0
		beq.s	Cred_SkipObjGfx
		bsr.w	divdevset		; load object graphics

Cred_SkipObjGfx:
		moveq	#plcid_Main2,d0
		bsr.w	divdevset		; load standard level graphics
		move.w	#120,(waittimer).w ; display a credit for 2 seconds
		bsr.w	fadein

Cred_WaitLoop:
		move.b	#4,(int_flg).w
		bsr.w	sync
		bsr.w	divdevcnt
		tst.w	(waittimer).w ; have 2 seconds elapsed?
		bne.s	Cred_WaitLoop	; if not, branch
		tst.l	(divdevwk).w ; have level gfx finished decompressing?
		bne.s	Cred_WaitLoop	; if not, branch
		cmpi.w	#9,(enddemono).w ; have the credits finished?
		beq.w	TryAgainEnd	; if yes, branch
		rts

; ---------------------------------------------------------------------------
; Ending sequence demo loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


EndingDemoLoad:
		move.w	(enddemono).w,d0
		andi.w	#$F,d0
		add.w	d0,d0
		move.w	EndDemo_Levels(pc,d0.w),d0 ; load level array
		move.w	d0,(stageno).w	; set level from level array
		addq.w	#1,(enddemono).w
		cmpi.w	#9,(enddemono).w ; have credits finished?
		bhs.s	EndDemo_Exit	; if yes, branch
		move.w	#$8001,(demoflag).w ; set demo+ending mode
		move.b	#demomd,(gmmode).w ; set game mode to 8 (demo)
		move.b	#3,(pl_suu).w	; set lives to 3
		moveq	#0,d0
		move.w	d0,(plring).w	; clear rings
		move.l	d0,(pltime).w	; clear time
		move.l	d0,(plscore).w	; clear score
		move.b	d0,(plflag).w ; clear lamppost counter
		cmpi.w	#4,(enddemono).w ; is SLZ demo running?
		bne.s	EndDemo_Exit	; if not, branch
		lea	(EndDemo_LampVar).l,a1 ; load lamppost variables
		lea	(plflag).w,a2
		move.w	#(EndDemo_LampVar_End-EndDemo_LampVar)/4-1,d0

EndDemo_LampLoad:
		move.l	(a1)+,(a2)+
		dbf	d0,EndDemo_LampLoad

EndDemo_Exit:
		rts
; End of function EndingDemoLoad

; ===========================================================================
; ---------------------------------------------------------------------------
; Levels used in the end sequence demos
; ---------------------------------------------------------------------------
EndDemo_Levels:	binclude	"misc/Demo Level Order - Ending.bin"

; ---------------------------------------------------------------------------
; Lamppost variables in the end sequence demo (Star Light Zone)
; ---------------------------------------------------------------------------
EndDemo_LampVar:
		dc.b 1,	1		; number of the last lamppost
		dc.w $A00, $62C		; x/y-axis position
		dc.w 13			; rings
		dc.l 0			; time
		dc.b 0,	0		; dynamic level event routine counter
		dc.w $800		; level bottom boundary
		dc.w $957, $5CC		; x/y axis screen position
		dc.w $4AB, $3A6, 0, $28C, 0, 0 ; scroll info
		dc.w $308		; water height
		dc.b 1,	1		; water routine and state
EndDemo_LampVar_End:
; ===========================================================================
; ---------------------------------------------------------------------------
; "TRY AGAIN" and "END" screens
; ---------------------------------------------------------------------------

TryAgainEnd:
		bsr.w	divdevwkclr
		bsr.w	fadeout
		lea	(vdp_control_port).l,a6
		move.w	#$8004,(a6)	; use 8-colour mode
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$9001,(a6)	; 64-cell hscroll size
		move.w	#$9200,(a6)	; window vertical position
		move.w	#$8B03,(a6)	; line scroll mode
		move.w	#$8720,(a6)	; set background colour (line 3; colour 0)
		clr.b	(waterflag).w
		bsr.w	scrinit

		clearRAM playerwk

		moveq	#plcid_TryAgain,d0
		bsr.w	alldevset	; load "TRY AGAIN" or "END" patterns

		clearRAM colorwk2

		moveq	#palid_Ending,d0
		bsr.w	colorset	; load ending palette
		clr.w	(colorwk2+$40).w
		move.b	#endboss_act,(v_endeggman).w ; load Eggman object
		jsr	(action).l
		jsr	(patset).l
		move.w	#1800,(waittimer).w ; show screen for 30 seconds
		bsr.w	fadein

; ---------------------------------------------------------------------------
; "TRY AGAIN" and "END" screen main loop
; ---------------------------------------------------------------------------
TryAg_MainLoop:
		bsr.w	pause
		move.b	#4,(int_flg).w
		bsr.w	sync
		jsr	(action).l
		jsr	(patset).l
		andi.b	#btnStart,(v_jpadpress1).w ; is Start button pressed?
		bne.s	TryAg_Exit	; if yes, branch
		tst.w	(waittimer).w ; has 30 seconds elapsed?
		beq.s	TryAg_Exit	; if yes, branch
		cmpi.b	#enddemomd,(gmmode).w
		beq.s	TryAg_MainLoop

TryAg_Exit:
		move.b	#logomd,(gmmode).w ; goto Sega screen
		rts

; ===========================================================================

; ---- begin _incObj/8B Try Again & End Eggman.asm
; ---------------------------------------------------------------------------
; Object 8B - Eggman on "TRY AGAIN" and "END" screens
; ---------------------------------------------------------------------------

endboss:	; disasm: EndEggman
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	EEgg_Index(pc,d0.w),d1
		jsr	EEgg_Index(pc,d1.w)
		jmp	(actionsub).l
; ===========================================================================
EEgg_Index:	dc.w EEgg_Main-EEgg_Index
		dc.w EEgg_Animate-EEgg_Index
		dc.w EEgg_Juggle-EEgg_Index
		dc.w EEgg_Wait-EEgg_Index

eegg_time = objoff_30		; time between juggle motions
; ===========================================================================

EEgg_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#$120,xposi(a0)
		move.w	#$F4,vposi(a0)
		move.l	#Map_EEgg,patbase(a0)
		move.w	#make_art_tile(ArtTile_Try_Again_Eggman,0,0),sproffset(a0)
		move.b	#0,actflg(a0)
		move.b	#2,sprpri(a0)
		move.b	#2,mstno(a0)	; use "END" animation
		cmpi.b	#6,(chaoscnt).w ; do you have all 6 emeralds?
		beq.s	EEgg_Animate	; if yes, branch

		move.b	#staff_act,(v_tryagain).w ; load credits object
		move.w	#9,(enddemono).w ; use "TRY AGAIN" text
		move.b	#edchaos2_act,(v_eggmanchaos).w ; load emeralds object on "TRY AGAIN" screen
		move.b	#0,mstno(a0)	; use "TRY AGAIN" animation

EEgg_Animate:	; Routine 2
		lea	(Ani_EEgg).l,a1
		jmp	(patchg).l
; ===========================================================================

EEgg_Juggle:	; Routine 4
		addq.b	#2,r_no0(a0)
		moveq	#2,d0
		btst	#0,mstno(a0)
		beq.s	.noflip
		neg.w	d0

.noflip:
		lea	(v_eggmanchaos).w,a1 ; get RAM address for emeralds
		moveq	#5,d1

.emeraldloop:
		move.b	d0,objoff_3E(a1)
		move.w	d0,d2
		asl.w	#3,d2
		add.b	d2,direc(a1)
		lea	actwide(a1),a1
		dbf	d1,.emeraldloop
		addq.b	#1,patno(a0)
		move.w	#112,eegg_time(a0)

EEgg_Wait:	; Routine 6
		subq.w	#1,eegg_time(a0) ; decrement timer
		bpl.s	.nochg		; branch if time remains
		bchg	#0,mstno(a0)
		move.b	#2,r_no0(a0) ; goto EEgg_Animate next

.nochg:
		rts

; ---- end _incObj/8B Try Again & End Eggman.asm
		include "_anim/Try Again & End Eggman.asm"
; ---- begin _incObj/8C Try Again Emeralds.asm
; ---------------------------------------------------------------------------
; Object 8C - chaos emeralds on the "TRY AGAIN" screen
; ---------------------------------------------------------------------------

edchaos2:	; disasm: TryChaos
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	TCha_Index(pc,d0.w),d1
		jsr	TCha_Index(pc,d1.w)
		jmp	(actionsub).l
; ===========================================================================
TCha_Index:	dc.w TCha_Main-TCha_Index
		dc.w TCha_Move-TCha_Index
; ===========================================================================

TCha_Main:	; Routine 0
		movea.l	a0,a1
		moveq	#0,d2
		moveq	#0,d3
		moveq	#5,d1
		sub.b	(chaoscnt).w,d1

.makeemerald:
		move.b	#edchaos2_act,actno(a1) ; load emerald object
		addq.b	#2,r_no0(a1)
		move.l	#edchaospat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Try_Again_Emeralds,0,0),sproffset(a1)
		move.b	#0,actflg(a1)
		move.b	#1,sprpri(a1)
		move.w	#$104,xposi(a1)
		move.w	#$120,objoff_38(a1)
		move.w	#$EC,vposi(a1)
		move.w	vposi(a1),objoff_3A(a1)
		move.b	#$1C,objoff_3C(a1)
		lea	(chaosflag).w,a3

.chkemerald:
		moveq	#0,d0
		move.b	(chaoscnt).w,d0
		subq.w	#1,d0
		bcs.s	.loc_5B42

.chkloop:
		cmp.b	(a3,d0.w),d2
		bne.s	.notgot
		addq.b	#1,d2
		bra.s	.chkemerald
; ===========================================================================

.notgot:
		dbf	d0,.chkloop

.loc_5B42:
		move.b	d2,patno(a1)
		addq.b	#1,patno(a1)
		addq.b	#1,d2
		move.b	#$80,direc(a1)
		move.b	d3,pattim(a1)
		move.b	d3,pattimm(a1)
		addi.w	#10,d3
		lea	actwide(a1),a1
		dbf	d1,.makeemerald	; repeat 5 times

TCha_Move:	; Routine 2
		tst.w	objoff_3E(a0)
		beq.s	locret_5BBA
		tst.b	pattim(a0)
		beq.s	loc_5B78
		subq.b	#1,pattim(a0)
		bne.s	loc_5B80

loc_5B78:
		move.w	objoff_3E(a0),d0
		add.w	d0,direc(a0)

loc_5B80:
		move.b	direc(a0),d0
		beq.s	loc_5B8C
		cmpi.b	#$80,d0
		bne.s	loc_5B96

loc_5B8C:
		clr.w	objoff_3E(a0)
		move.b	pattimm(a0),pattim(a0)

loc_5B96:
		jsr	(sinset).l
		moveq	#0,d4
		move.b	objoff_3C(a0),d4
		muls.w	d4,d1
		asr.l	#8,d1
		muls.w	d4,d0
		asr.l	#8,d0
		add.w	objoff_38(a0),d1
		add.w	objoff_3A(a0),d0
		move.w	d1,xposi(a0)
		move.w	d0,vposi(a0)

locret_5BBA:
		rts

; ---- end _incObj/8C Try Again Emeralds.asm
Map_EEgg:	include	"_maps/Try Again & End Eggman.asm"

; ---------------------------------------------------------------------------
; Ending sequence demos
; ---------------------------------------------------------------------------
end0demo:	binclude	"demodata/Ending - GHZ1.bin"	; disasm: Demo_EndGHZ1
		even
end1demo:	binclude	"demodata/Ending - MZ.bin"	; disasm: Demo_EndMZ
		even
end2demo:	binclude	"demodata/Ending - SYZ.bin"	; disasm: Demo_EndSYZ
		even
end3demo:	binclude	"demodata/Ending - LZ.bin"	; disasm: Demo_EndLZ
		even
end4demo:	binclude	"demodata/Ending - SLZ.bin"	; disasm: Demo_EndSLZ
		even
end5demo:	binclude	"demodata/Ending - SBZ1.bin"	; disasm: Demo_EndSBZ1
		even
end6demo:	binclude	"demodata/Ending - SBZ2.bin"	; disasm: Demo_EndSBZ2
		even
end7demo:	binclude	"demodata/Ending - GHZ2.bin"	; disasm: Demo_EndGHZ2
		even
