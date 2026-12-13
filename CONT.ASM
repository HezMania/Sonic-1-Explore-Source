; ===========================================================================
; CONT.ASM
; Original file date 1991-04-26, ROM range 004CEC-0050F1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ===========================================================================

; ---------------------------------------------------------------------------
; Continue screen
; ---------------------------------------------------------------------------

continue:	; disasm: GM_Continue
		bsr.w	fadeout
		disable_ints
		disable_display
		lea	(vdp_control_port).l,a6
		move.w	#$8004,(a6)	; 8 colour mode
		move.w	#$8700,(a6)	; background colour
		bsr.w	scrinit

		clearRAM playerwk

		locVRAM	ArtTile_Title_Card*tile_size
		lea	(zonecg).l,a0 ; load title card patterns
		bsr.w	bitdev
		locVRAM	ArtTile_Continue_Sonic*tile_size
		lea	(contcg).l,a0 ; load Sonic patterns
		bsr.w	bitdev
		locVRAM	ArtTile_Mini_Sonic*tile_size
		lea	(sdsoniccg).l,a0 ; load continue screen patterns
		bsr.w	bitdev
		moveq	#10,d1
		jsr	(contwrt).l	; run countdown (start from 10)
		moveq	#palid_Continue,d0
		bsr.w	colorset	; load continue screen palette
		move.b	#bgm_Continue,d0
		bsr.w	bgmset	; play continue music
		move.w	#659,(waittimer).w ; set time delay to 11 seconds
		clr.l	(scra_h_posit).w
		move.l	#$1000000,(scra_v_posit).w
		move.b	#contplay_act,(v_player).w ; load Sonic object
		move.b	#cont_act,(v_continuetext).w ; load continue screen objects
		move.b	#cont_act,(v_continuelight).w
		move.b	#3,(v_continuelight+sprpri).w
		move.b	#4,(v_continuelight+patno).w
		move.b	#cont_act,(v_continueicon).w
		move.b	#4,(v_continueicon+r_no0).w
		jsr	(action).l
		jsr	(patset).l
		enable_display
		bsr.w	fadein

; ---------------------------------------------------------------------------
; Continue screen main loop
; ---------------------------------------------------------------------------

Cont_MainLoop:
		move.b	#$16,(int_flg).w
		bsr.w	sync
		cmpi.b	#6,(v_player+r_no0).w
		bhs.s	loc_4DF2
		disable_ints
		move.w	(waittimer).w,d1
		divu.w	#60,d1
		andi.l	#$F,d1
		jsr	(contwrt).l
		enable_ints

loc_4DF2:
		jsr	(action).l
		jsr	(patset).l
		cmpi.w	#$180,(v_player+xposi).w ; has Sonic run off screen?
		bhs.s	Cont_GotoLevel	; if yes, branch
		cmpi.b	#6,(v_player+r_no0).w
		bhs.s	Cont_MainLoop
		tst.w	(waittimer).w
		bne.w	Cont_MainLoop
		move.b	#logomd,(gmmode).w ; go to Sega screen
		rts
; ===========================================================================

Cont_GotoLevel:
		move.b	#gamemd,(gmmode).w ; set screen mode to $0C (level)
		move.b	#3,(pl_suu).w	; set lives to 3
		moveq	#0,d0
		move.w	d0,(plring).w	; clear rings
		move.l	d0,(pltime).w	; clear time
		move.l	d0,(plscore).w	; clear score
		move.b	d0,(plflag).w ; clear lamppost count
		subq.b	#1,(continue_suu).w ; subtract 1 from continues
		rts
; ===========================================================================

; ---- begin _incObj/80 Continue Screen Elements.asm
; ---------------------------------------------------------------------------
; Object 80 - Continue screen elements
; ---------------------------------------------------------------------------

cont:	; disasm: ContScrItem
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	CSI_Index(pc,d0.w),d1
		jmp	CSI_Index(pc,d1.w)
; ===========================================================================
CSI_Index:	dc.w CSI_Main-CSI_Index
		dc.w CSI_Display-CSI_Index
		dc.w CSI_MakeMiniSonic-CSI_Index
		dc.w CSI_ChkDel-CSI_Index
; ===========================================================================

CSI_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_ContScr,patbase(a0)
		move.w	#make_art_tile(ArtTile_Continue_Sonic,0,1),sproffset(a0)
		move.b	#0,actflg(a0)
		move.b	#$3C,sprhsize(a0)
		move.w	#$120,xposi(a0)
		move.w	#$C0,vposi(a0)
		move.w	#0,(plring).w	; clear rings

CSI_Display:	; Routine 2
		jmp	(actionsub).l
; ===========================================================================

CSI_MiniSonicPos:
		dc.w $116, $12A, $102, $13E, $EE, $152, $DA, $166, $C6
		dc.w $17A, $B2,	$18E, $9E, $1A2, $8A

CSI_MakeMiniSonic:
		; Routine 4
		movea.l	a0,a1
		lea	(CSI_MiniSonicPos).l,a2
		moveq	#0,d1
		move.b	(continue_suu).w,d1
		subq.b	#2,d1
		bcc.s	CSI_MoreThan1
		jmp	(frameout).l	; cancel if you have 0-1 continues

CSI_MoreThan1:
		moveq	#1,d3
		cmpi.b	#14,d1		; do you have fewer than 16 continues
		blo.s	CSI_FewerThan16	; if yes, branch

		moveq	#0,d3
		moveq	#14,d1		; cap at 15 mini-Sonics

CSI_FewerThan16:
		move.b	d1,d2
		andi.b	#1,d2

CSI_MiniSonicLoop:
		_move.b	#cont_act,actno(a1) ; load mini-Sonic object
		move.w	(a2)+,xposi(a1)	; use above data for x-axis position
		tst.b	d2		; do you have an even number of continues?
		beq.s	CSI_Even	; if yes, branch
		subi.w	#$A,xposi(a1)	; shift mini-Sonics slightly to the right

CSI_Even:
		move.w	#$D0,vposi(a1)
		move.b	#6,patno(a1)
		move.b	#6,r_no0(a1)
		move.l	#Map_ContScr,patbase(a1)
		move.w	#make_art_tile(ArtTile_Mini_Sonic,0,1),sproffset(a1)
		move.b	#0,actflg(a1)
		lea	actwide(a1),a1
		dbf	d1,CSI_MiniSonicLoop ; repeat for number of continues

		lea	-actwide(a1),a1
		move.b	d3,userflag(a1)

CSI_ChkDel:	; Routine 6
		tst.b	userflag(a0)	; do you have 16 or more continues?
		beq.s	CSI_Animate	; if yes, branch
		cmpi.b	#6,(v_player+r_no0).w ; is Sonic running?
		blo.s	CSI_Animate	; if not, branch
		move.b	(v_vbla_byte).w,d0
		andi.b	#1,d0
		bne.s	CSI_Animate
		tst.w	(v_player+xspeed).w ; is Sonic running?
		bne.s	CSI_Delete	; if yes, goto delete
		rts

CSI_Animate:
		move.b	(v_vbla_byte).w,d0
		andi.b	#$F,d0
		bne.s	CSI_Display2
		bchg	#0,patno(a0)

CSI_Display2:
		jmp	(actionsub).l
; ===========================================================================

CSI_Delete:
		jmp	(frameout).l

; ---- end _incObj/80 Continue Screen Elements.asm
; ---- begin _incObj/81 Continue Screen Sonic.asm
; ---------------------------------------------------------------------------
; Object 81 - Sonic on the continue screen
; ---------------------------------------------------------------------------

contplay:	; disasm: ContSonic
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	CSon_Index(pc,d0.w),d1
		jsr	CSon_Index(pc,d1.w)
		jmp	(actionsub).l
; ===========================================================================
CSon_Index:	dc.w CSon_Main-CSon_Index
		dc.w CSon_ChkLand-CSon_Index
		dc.w CSon_Animate-CSon_Index
		dc.w CSon_Run-CSon_Index
; ===========================================================================

CSon_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#$A0,xposi(a0)
		move.w	#$C0,yposi(a0)
		move.l	#playpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#2,sprpri(a0)
		move.b	#id_Float3,mstno(a0) ; use "floating" animation
		move.w	#$400,yspeed(a0) ; make Sonic fall from above

CSon_ChkLand:	; Routine 2
		cmpi.w	#$1A0,yposi(a0)	; has Sonic landed yet?
		bne.s	CSon_ShowFall	; if not, branch

		addq.b	#2,r_no0(a0)
		clr.w	yspeed(a0)	; stop Sonic falling
		move.l	#Map_ContScr,patbase(a0)
		move.w	#make_art_tile(ArtTile_Continue_Sonic,0,1),sproffset(a0)
		move.b	#id_Walk,mstno(a0)
		bra.s	CSon_Animate

CSon_ShowFall:
		jsr	(speedset2).l
		jsr	(patchgmain).l
		jmp	(playwrt).l
; ===========================================================================

CSon_Animate:	; Routine 4
		tst.b	(v_jpadpress1).w ; is Start button pressed?
		bmi.s	CSon_GetUp	; if yes, branch
		lea	(AniScript_CSon).l,a1
		jmp	(patchg).l

CSon_GetUp:
		addq.b	#2,r_no0(a0)
		move.l	#playpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),sproffset(a0)
		move.b	#id_Float4,mstno(a0) ; use "getting up" animation
		clr.w	mspeed(a0)
		subq.w	#8,yposi(a0)
		move.b	#bgm_Fade,d0
		bsr.w	soundset ; fade out music

CSon_Run:	; Routine 6
		cmpi.w	#$800,mspeed(a0) ; check Sonic's inertia
		bne.s	CSon_AddInertia	; if too low, branch
		move.w	#$1000,xspeed(a0) ; move Sonic to the right
		bra.s	CSon_ShowRun

CSon_AddInertia:
		addi.w	#$20,mspeed(a0) ; increase inertia

CSon_ShowRun:
		jsr	(speedset2).l
		jsr	(patchgmain).l
		jmp	(playwrt).l

; ---- end _incObj/81 Continue Screen Sonic.asm
		include	"_anim/Continue Screen Sonic.asm"
Map_ContScr:	include	"_maps/Continue Screen.asm"
