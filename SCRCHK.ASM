; ===========================================================================
; SCRCHK.ASM
; Original file date 1991-05-15, ROM range 0073B6-0079A5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original SCRCHK.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [SCRCHK.ASM:206] …move.w #$1e24,xposi(a1) ;boss2.asmでセット。
;     "Set in boss2.asm.” (the line itself is commented out)"
;     (annotates: zone23chk (LZ3) boss spawn (§0 #18))
; [SCRCHK.ASM:400] 縦スクロールのリミット。
;     "Vertical scroll limit."
;     (annotates: zone43chk0 (SLZ3))
; [SCRCHK.ASM:408] ボスを出してもいいか？
;     "OK to bring out the boss?"
;     (annotates: zone43chk1)
; [SCRCHK.ASM:525 / 530] Ｖスクロールを固定。
;     "Fix the V scroll."
;     (annotates: zone62chk_0 (SBZ2))
; [SCRCHK.ASM:526 / 541] 崩れる床をセット。
;     "Place the collapsing floor."
;     (annotates: zone62chk_1 (b6blk_act))
; [SCRCHK.ASM:527 / 553] ボスをセット。
;     "Place the boss."
;     (annotates: zone62chk_2)
; [SCRCHK.ASM:528] Ｈスクロールを止める。
;     "Stop the H scroll."
;     (annotates: jump-table entry for zone62chk_3)
; [SCRCHK.ASM:567] スクロールのタガを外す。
;     "Take the hoops off the scroll” (idiom: remove the restraint)"
;     (annotates: zone62chk_3 label: the same routine described with the opposite idea from line 528. The code keeps locking the left edge until x ≥ $2050, then stops.)
; [SCRCHK.ASM:588] 戻れなくする。
;     "Make it impossible to go back."
;     (annotates: zone63chk_0 (FZ))


; End of function LevelLayoutLoad2

; ---- begin _inc/DynamicLevelEvents.asm
; ---------------------------------------------------------------------------
; Dynamic level events
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrchk:	; disasm: DynamicLevelEvents
		moveq	#0,d0
		move.b	(stageno).w,d0
		add.w	d0,d0
		move.w	DLE_Index(pc,d0.w),d0
		jsr	DLE_Index(pc,d0.w) ; run level-specific events
		moveq	#2,d1
		move.w	(scralim_n_down).w,d0
		sub.w	(scralim_down).w,d0 ; has lower level boundary changed recently?
		beq.s	DLE_NoChg	; if not, branch
		bcc.s	loc_6DAC

		neg.w	d1
		move.w	(scra_v_posit).w,d0
		cmp.w	(scralim_n_down).w,d0
		bls.s	loc_6DA0
		move.w	d0,(scralim_down).w
		andi.w	#$FFFE,(scralim_down).w

loc_6DA0:
		add.w	d1,(scralim_down).w
		move.b	#1,(limmoveflag).w

DLE_NoChg:
		rts
; ===========================================================================

loc_6DAC:
		move.w	(scra_v_posit).w,d0
		addq.w	#8,d0
		cmp.w	(scralim_down).w,d0
		blo.s	loc_6DC4
		btst	#1,(v_player+cddat).w
		beq.s	loc_6DC4
		add.w	d1,d1
		add.w	d1,d1

loc_6DC4:
		add.w	d1,(scralim_down).w
		move.b	#1,(limmoveflag).w
		rts
; End of function DynamicLevelEvents

; ===========================================================================
; ---------------------------------------------------------------------------
; Offset index for dynamic level events
; ---------------------------------------------------------------------------
DLE_Index:	dc.w DLE_GHZ-DLE_Index, DLE_LZ-DLE_Index
		dc.w DLE_MZ-DLE_Index, DLE_SLZ-DLE_Index
		dc.w DLE_SYZ-DLE_Index, DLE_SBZ-DLE_Index
		zonewarning DLE_Index,2
		dc.w DLE_Ending-DLE_Index
; ===========================================================================
; ---------------------------------------------------------------------------
; Green Hill Zone dynamic level events
; ---------------------------------------------------------------------------

DLE_GHZ:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DLE_GHZx(pc,d0.w),d0
		jmp	DLE_GHZx(pc,d0.w)
; ===========================================================================
DLE_GHZx:	dc.w DLE_GHZ1-DLE_GHZx
		dc.w DLE_GHZ2-DLE_GHZx
		dc.w DLE_GHZ3-DLE_GHZx
; ===========================================================================

DLE_GHZ1:
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		bne.s	locret_6E08
	endif
		move.w	#$300,(scralim_n_down).w ; set lower y-boundary
		cmpi.w	#$1780,(scra_h_posit).w ; has the camera reached $1780 on x-axis?
		blo.s	locret_6E08	; if not, branch
		move.w	#$400,(scralim_n_down).w ; set lower y-boundary

locret_6E08:
		rts
; ===========================================================================

DLE_GHZ2:
		move.w	#$300,(scralim_n_down).w
		cmpi.w	#$ED0,(scra_h_posit).w
		blo.s	locret_6E3A
		move.w	#$200,(scralim_n_down).w
		cmpi.w	#$1600,(scra_h_posit).w
		blo.s	locret_6E3A
		move.w	#$400,(scralim_n_down).w
		cmpi.w	#$1D60,(scra_h_posit).w
		blo.s	locret_6E3A
		move.w	#$300,(scralim_n_down).w

locret_6E3A:
		rts
; ===========================================================================

DLE_GHZ3:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_6E4A(pc,d0.w),d0
		jmp	off_6E4A(pc,d0.w)
; ===========================================================================
off_6E4A:	dc.w DLE_GHZ3main-off_6E4A
		dc.w DLE_GHZ3boss-off_6E4A
		dc.w DLE_GHZ3end-off_6E4A
; ===========================================================================

DLE_GHZ3main:
		move.w	#$300,(scralim_n_down).w
		cmpi.w	#$380,(scra_h_posit).w
		blo.s	locret_6E96
		move.w	#$310,(scralim_n_down).w
		cmpi.w	#$960,(scra_h_posit).w
		blo.s	locret_6E96
		cmpi.w	#$280,(scra_v_posit).w
		blo.s	loc_6E98
		move.w	#$400,(scralim_n_down).w
		cmpi.w	#$1380,(scra_h_posit).w
		bhs.s	loc_6E8E
		move.w	#$4C0,(scralim_n_down).w
		move.w	#$4C0,(scralim_down).w

loc_6E8E:
		cmpi.w	#$1700,(scra_h_posit).w
		bhs.s	loc_6E98

locret_6E96:
		rts
; ===========================================================================

loc_6E98:
		move.w	#boss_ghz_y,(scralim_n_down).w
		addq.b	#2,(zone_flag).w
		rts
; ===========================================================================

DLE_GHZ3boss:
		cmpi.w	#$960,(scra_h_posit).w
		bhs.s	loc_6EB0
		subq.b	#2,(zone_flag).w

loc_6EB0:
		cmpi.w	#boss_ghz_x,(scra_h_posit).w
		blo.s	locret_6EE8
		bsr.w	actwkchk
		bne.s	loc_6ED0
		_move.b	#boss1_act,actno(a1) ; load GHZ boss object
		move.w	#boss_ghz_x+$100,xposi(a1)
		move.w	#boss_ghz_y-$80,yposi(a1)

loc_6ED0:
		move.w	#bgm_Boss,d0
		bsr.w	bgmset	; play boss music
		move.b	#1,(bossstart).w ; lock screen
		addq.b	#2,(zone_flag).w
		moveq	#plcid_Boss,d0
		bra.w	divdevset		; load boss patterns
; ===========================================================================

locret_6EE8:
		rts
; ===========================================================================

DLE_GHZ3end:
		move.w	(scra_h_posit).w,(scralim_left).w
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Labyrinth Zone dynamic level events
; ---------------------------------------------------------------------------

DLE_LZ:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DLE_LZx(pc,d0.w),d0
		jmp	DLE_LZx(pc,d0.w)
; ===========================================================================
DLE_LZx:	dc.w DLE_LZ12-DLE_LZx
		dc.w DLE_LZ12-DLE_LZx
		dc.w DLE_LZ3-DLE_LZx
		dc.w DLE_SBZ3-DLE_LZx
; ===========================================================================

DLE_LZ12:
		rts
; ===========================================================================

DLE_LZ3:
		tst.b	(switchflag+$F).w	; has switch $F been pressed?
		beq.s	loc_6F28	; if not, branch
		lea	(mapwka+$80*2+6).w,a1
		cmpi.b	#7,(a1)
		beq.s	loc_6F28
		move.b	#7,(a1)		; modify level layout
		move.w	#sfx_Rumbling,d0
		bsr.w	soundset ; play rumbling sound

loc_6F28:
		tst.b	(zone_flag).w
		bne.s	locret_6F64
		cmpi.w	#boss_lz_x-$140,(scra_h_posit).w
		blo.s	locret_6F62
		cmpi.w	#boss_lz_y+$540,(scra_v_posit).w
		bhs.s	locret_6F62
		bsr.w	actwkchk
		bne.s	loc_6F4A
		_move.b	#boss2_act,actno(a1) ; load LZ boss object

loc_6F4A:
		move.w	#bgm_Boss,d0
		bsr.w	bgmset	; play boss music
		move.b	#1,(bossstart).w ; lock screen
		addq.b	#2,(zone_flag).w
		moveq	#plcid_Boss,d0
		bra.w	divdevset		; load boss patterns
; ===========================================================================

locret_6F62:
		rts
; ===========================================================================

locret_6F64:
		rts
; ===========================================================================

DLE_SBZ3:
		cmpi.w	#$D00,(scra_h_posit).w
		blo.s	locret_6F8C
		cmpi.w	#$18,(v_player+yposi).w ; has Sonic reached the top of the level?
		bhs.s	locret_6F8C	; if not, branch
		clr.b	(plflag).w
		move.w	#1,(gameflag).w ; restart level
		move.w	#(id_SBZ<<8)+2,(stageno).w ; set level number to 0502 (FZ)
		move.b	#1,(playerflag).w ; lock controls

locret_6F8C:
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Marble Zone dynamic level events
; ---------------------------------------------------------------------------

DLE_MZ:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DLE_MZx(pc,d0.w),d0
		jmp	DLE_MZx(pc,d0.w)
; ===========================================================================
DLE_MZx:	dc.w DLE_MZ1-DLE_MZx
		dc.w DLE_MZ2-DLE_MZx
		dc.w DLE_MZ3-DLE_MZx
; ===========================================================================

DLE_MZ1:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_6FB2(pc,d0.w),d0
		jmp	off_6FB2(pc,d0.w)
; ===========================================================================
off_6FB2:	dc.w loc_6FBA-off_6FB2
		dc.w loc_6FEA-off_6FB2
		dc.w loc_702E-off_6FB2
		dc.w loc_7050-off_6FB2
; ===========================================================================

loc_6FBA:
		move.w	#$1D0,(scralim_n_down).w
		cmpi.w	#$700,(scra_h_posit).w
		blo.s	locret_6FE8
		move.w	#$220,(scralim_n_down).w
		cmpi.w	#$D00,(scra_h_posit).w
		blo.s	locret_6FE8
		move.w	#$340,(scralim_n_down).w
		cmpi.w	#$340,(scra_v_posit).w
		blo.s	locret_6FE8
		addq.b	#2,(zone_flag).w

locret_6FE8:
		rts
; ===========================================================================

loc_6FEA:
		cmpi.w	#$340,(scra_v_posit).w
		bhs.s	loc_6FF8
		subq.b	#2,(zone_flag).w
		rts
; ===========================================================================

loc_6FF8:
		move.w	#0,(scralim_up).w
		cmpi.w	#$E00,(scra_h_posit).w
		bhs.s	locret_702C
		move.w	#$340,(scralim_up).w
		move.w	#$340,(scralim_n_down).w
		cmpi.w	#$A90,(scra_h_posit).w
		bhs.s	locret_702C
		move.w	#$500,(scralim_n_down).w
		cmpi.w	#$370,(scra_v_posit).w
		blo.s	locret_702C
		addq.b	#2,(zone_flag).w

locret_702C:
		rts
; ===========================================================================

loc_702E:
		cmpi.w	#$370,(scra_v_posit).w
		bhs.s	loc_703C
		subq.b	#2,(zone_flag).w
		rts
; ===========================================================================

loc_703C:
		cmpi.w	#$500,(scra_v_posit).w
		blo.s	locret_704E
	if Revision<>0
		cmpi.w	#$B80,(scra_h_posit).w
		bcs.s	locret_704E
	endif
		move.w	#$500,(scralim_up).w
		addq.b	#2,(zone_flag).w

locret_704E:
		rts
; ===========================================================================

loc_7050:
	if Revision<>0
		cmpi.w	#$B80,(scra_h_posit).w
		bcc.s	locj_76B8
		cmpi.w	#$340,(scralim_up).w
		beq.s	locret_7072
		subq.w	#2,(scralim_up).w
		rts
locj_76B8:
		cmpi.w	#$500,(scralim_up).w
		beq.s	locj_76CE
		cmpi.w	#$500,(scra_v_posit).w
		bcs.s	locret_7072
		move.w	#$500,(scralim_up).w
locj_76CE:
	endif

		cmpi.w	#$E70,(scra_h_posit).w
		blo.s	locret_7072
		move.w	#0,(scralim_up).w
		move.w	#$500,(scralim_n_down).w
		cmpi.w	#$1430,(scra_h_posit).w
		blo.s	locret_7072
		move.w	#$210,(scralim_n_down).w

locret_7072:
		rts
; ===========================================================================

DLE_MZ2:
		move.w	#$520,(scralim_n_down).w
		cmpi.w	#$1700,(scra_h_posit).w
		blo.s	locret_7088
		move.w	#$200,(scralim_n_down).w

locret_7088:
		rts
; ===========================================================================

DLE_MZ3:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_7098(pc,d0.w),d0
		jmp	off_7098(pc,d0.w)
; ===========================================================================
off_7098:	dc.w DLE_MZ3boss-off_7098
		dc.w DLE_MZ3end-off_7098
; ===========================================================================

DLE_MZ3boss:
		move.w	#$720,(scralim_n_down).w
		cmpi.w	#boss_mz_x-$2A0,(scra_h_posit).w
		blo.s	locret_70E8
		move.w	#boss_mz_y,(scralim_n_down).w
		cmpi.w	#boss_mz_x-$10,(scra_h_posit).w
		blo.s	locret_70E8
		bsr.w	actwkchk
		bne.s	loc_70D0
		_move.b	#boss3_act,actno(a1) ; load MZ boss object
		move.w	#boss_mz_x+$1F0,xposi(a1)
		move.w	#boss_mz_y+$1C,yposi(a1)

loc_70D0:
		move.w	#bgm_Boss,d0
		bsr.w	bgmset	; play boss music
		move.b	#1,(bossstart).w ; lock screen
		addq.b	#2,(zone_flag).w
		moveq	#plcid_Boss,d0
		bra.w	divdevset		; load boss patterns
; ===========================================================================

locret_70E8:
		rts
; ===========================================================================

DLE_MZ3end:
		move.w	(scra_h_posit).w,(scralim_left).w
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Star Light Zone dynamic level events
; ---------------------------------------------------------------------------

DLE_SLZ:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DLE_SLZx(pc,d0.w),d0
		jmp	DLE_SLZx(pc,d0.w)
; ===========================================================================
DLE_SLZx:	dc.w DLE_SLZ12-DLE_SLZx
		dc.w DLE_SLZ12-DLE_SLZx
		dc.w DLE_SLZ3-DLE_SLZx
; ===========================================================================

DLE_SLZ12:
		rts
; ===========================================================================

DLE_SLZ3:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_7118(pc,d0.w),d0
		jmp	off_7118(pc,d0.w)
; ===========================================================================
off_7118:	dc.w DLE_SLZ3main-off_7118
		dc.w DLE_SLZ3boss-off_7118
		dc.w DLE_SLZ3end-off_7118
; ===========================================================================

DLE_SLZ3main:
		cmpi.w	#boss_slz_x-$190,(scra_h_posit).w
		blo.s	locret_7130
		move.w	#boss_slz_y,(scralim_n_down).w
		addq.b	#2,(zone_flag).w

locret_7130:
		rts
; ===========================================================================

DLE_SLZ3boss:
		cmpi.w	#boss_slz_x,(scra_h_posit).w
		blo.s	locret_715C
		bsr.w	actwkchk
		bne.s	loc_7144
		move.b	#boss4_act,actno(a1) ; load SLZ boss object

loc_7144:
		move.w	#bgm_Boss,d0
		bsr.w	bgmset	; play boss music
		move.b	#1,(bossstart).w ; lock screen
		addq.b	#2,(zone_flag).w
		moveq	#plcid_Boss,d0
		bra.w	divdevset		; load boss patterns
; ===========================================================================

locret_715C:
		rts
; ===========================================================================

DLE_SLZ3end:
		move.w	(scra_h_posit).w,(scralim_left).w
		rts
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Spring Yard Zone dynamic level events
; ---------------------------------------------------------------------------

DLE_SYZ:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DLE_SYZx(pc,d0.w),d0
		jmp	DLE_SYZx(pc,d0.w)
; ===========================================================================
DLE_SYZx:	dc.w DLE_SYZ1-DLE_SYZx
		dc.w DLE_SYZ2-DLE_SYZx
		dc.w DLE_SYZ3-DLE_SYZx
; ===========================================================================

DLE_SYZ1:
		rts
; ===========================================================================

DLE_SYZ2:
		move.w	#$520,(scralim_n_down).w
		cmpi.w	#$25A0,(scra_h_posit).w
		blo.s	locret_71A2
		move.w	#$420,(scralim_n_down).w
		cmpi.w	#$4D0,(v_player+yposi).w
		blo.s	locret_71A2
		move.w	#$520,(scralim_n_down).w

locret_71A2:
		rts
; ===========================================================================

DLE_SYZ3:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_71B2(pc,d0.w),d0
		jmp	off_71B2(pc,d0.w)
; ===========================================================================
off_71B2:	dc.w DLE_SYZ3main-off_71B2
		dc.w DLE_SYZ3boss-off_71B2
		dc.w DLE_SYZ3end-off_71B2
; ===========================================================================

DLE_SYZ3main:
		cmpi.w	#boss_syz_x-$140,(scra_h_posit).w
		blo.s	locret_71CE
		bsr.w	actwkchk
		bne.s	locret_71CE
		move.b	#b5blk_act,actno(a1) ; load blocks that boss picks up
		addq.b	#2,(zone_flag).w

locret_71CE:
		rts
; ===========================================================================

DLE_SYZ3boss:
		cmpi.w	#boss_syz_x,(scra_h_posit).w
		blo.s	locret_7200
		move.w	#boss_syz_y,(scralim_n_down).w
		bsr.w	actwkchk
		bne.s	loc_71EC
		move.b	#boss5_act,actno(a1) ; load SYZ boss object
		addq.b	#2,(zone_flag).w

loc_71EC:
		move.w	#bgm_Boss,d0
		bsr.w	bgmset	; play boss music
		move.b	#1,(bossstart).w ; lock screen
		moveq	#plcid_Boss,d0
		bra.w	divdevset		; load boss patterns
; ===========================================================================

locret_7200:
		rts
; ===========================================================================

DLE_SYZ3end:
		move.w	(scra_h_posit).w,(scralim_left).w
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Scrap Brain Zone dynamic level events
; ---------------------------------------------------------------------------

DLE_SBZ:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DLE_SBZx(pc,d0.w),d0
		jmp	DLE_SBZx(pc,d0.w)
; ===========================================================================
DLE_SBZx:	dc.w DLE_SBZ1-DLE_SBZx
		dc.w DLE_SBZ2-DLE_SBZx
		dc.w DLE_FZ-DLE_SBZx
; ===========================================================================

DLE_SBZ1:
		move.w	#$720,(scralim_n_down).w
		cmpi.w	#$1880,(scra_h_posit).w
		blo.s	locret_7242
		move.w	#$620,(scralim_n_down).w
		cmpi.w	#$2000,(scra_h_posit).w
		blo.s	locret_7242
		move.w	#$2A0,(scralim_n_down).w

locret_7242:
		rts
; ===========================================================================

DLE_SBZ2:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_7252(pc,d0.w),d0
		jmp	off_7252(pc,d0.w)
; ===========================================================================
off_7252:	dc.w DLE_SBZ2main-off_7252
		dc.w DLE_SBZ2boss-off_7252
		dc.w DLE_SBZ2boss2-off_7252
		dc.w DLE_SBZ2end-off_7252
; ===========================================================================

DLE_SBZ2main:
		move.w	#$800,(scralim_n_down).w
		cmpi.w	#$1800,(scra_h_posit).w
		blo.s	locret_727A
		move.w	#boss_sbz2_y,(scralim_n_down).w
		cmpi.w	#$1E00,(scra_h_posit).w
		blo.s	locret_727A
		addq.b	#2,(zone_flag).w

locret_727A:
		rts
; ===========================================================================

DLE_SBZ2boss:
		cmpi.w	#boss_sbz2_x-$1A0,(scra_h_posit).w
		blo.s	locret_7298
		bsr.w	actwkchk
		bne.s	locret_7298
		move.b	#b6blk_act,actno(a1) ; load collapsing block object
		addq.b	#2,(zone_flag).w
		moveq	#plcid_EggmanSBZ2,d0
		bra.w	divdevset		; load SBZ2 Eggman patterns
; ===========================================================================

locret_7298:
		rts
; ===========================================================================

DLE_SBZ2boss2:
		cmpi.w	#boss_sbz2_x-$F0,(scra_h_posit).w
		blo.s	loc_72B6
		bsr.w	actwkchk
		bne.s	loc_72B0
		move.b	#boss6_act,actno(a1) ; load SBZ2 Eggman object
		addq.b	#2,(zone_flag).w

loc_72B0:
		move.b	#1,(bossstart).w ; lock screen

loc_72B6:
		bra.s	loc_72C2
; ===========================================================================

DLE_SBZ2end:
		cmpi.w	#boss_sbz2_x,(scra_h_posit).w
		blo.s	loc_72C2
		rts
; ===========================================================================

loc_72C2:
		move.w	(scra_h_posit).w,(scralim_left).w
		rts
; ===========================================================================

DLE_FZ:
		moveq	#0,d0
		move.b	(zone_flag).w,d0
		move.w	off_72D8(pc,d0.w),d0
		jmp	off_72D8(pc,d0.w)
; ===========================================================================
off_72D8:	dc.w DLE_FZmain-off_72D8, DLE_FZboss-off_72D8
		dc.w DLE_FZend-off_72D8, locret_7322-off_72D8
		dc.w DLE_FZend2-off_72D8
; ===========================================================================

DLE_FZmain:
		cmpi.w	#boss_fz_x-$308,(scra_h_posit).w
		blo.s	loc_72F4
		addq.b	#2,(zone_flag).w
		moveq	#plcid_FZBoss,d0
		bsr.w	divdevset		; load FZ boss patterns

loc_72F4:
		bra.s	loc_72C2
; ===========================================================================

DLE_FZboss:
		cmpi.w	#boss_fz_x-$150,(scra_h_posit).w
		blo.s	loc_7312
		bsr.w	actwkchk
		bne.s	loc_7312
		move.b	#boss7_act,actno(a1) ; load FZ boss object
		addq.b	#2,(zone_flag).w
		move.b	#1,(bossstart).w ; lock screen

loc_7312:
		bra.s	loc_72C2
; ===========================================================================

DLE_FZend:
		cmpi.w	#boss_fz_x,(scra_h_posit).w
		blo.s	loc_7320
		addq.b	#2,(zone_flag).w

loc_7320:
		bra.s	loc_72C2
; ===========================================================================

locret_7322:
		rts
; ===========================================================================

DLE_FZend2:
		bra.s	loc_72C2
; ===========================================================================
; ---------------------------------------------------------------------------
; Ending sequence dynamic level events (empty)
; ---------------------------------------------------------------------------

DLE_Ending:
		rts

; ---- end _inc/DynamicLevelEvents.asm
