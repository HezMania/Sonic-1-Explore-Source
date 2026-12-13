; ===========================================================================
; LOGO.ASM
; Original file date 1991-05-14, ROM range 002DD2-002EF3 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ===========================================================================
; ---------------------------------------------------------------------------
; Sega screen
; ---------------------------------------------------------------------------

logo:	; disasm: GM_Sega
		move.b	#bgm_Stop,d0
		bsr.w	soundset ; stop music
		bsr.w	divdevwkclr
		bsr.w	fadeout
		lea	(vdp_control_port).l,a6
		move.w	#$8004,(a6)	; use 8-colour mode
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$8700,(a6)	; set background colour (palette entry 0)
		move.w	#$8B00,(a6)	; full-screen vertical scrolling
		clr.b	(waterflag).w
		disable_ints
		disable_display
		bsr.w	scrinit
		locVRAM	ArtTile_Sega_Tiles*tile_size
		lea	(logocg).l,a0 ; load Sega logo patterns
		bsr.w	bitdev
		lea	(v_ram_start).l,a1
		lea	(logomap).l,a0 ; load Sega logo mappings
		move.w	#make_art_tile(ArtTile_Sega_Tiles,0,FALSE),d0
		bsr.w	mapdevr

		copyTilemap	v_ram_start,vram_bg+$510,24,8
		copyTilemap	v_ram_start+24*8*2,vram_fg,40,28

	if Revision<>0
		tst.b	(mdstatus).w	; is console Japanese?
		bmi.s	.loadpal
		copyTilemap	v_ram_start+$A40,vram_fg+$53A,3,2 ; hide "TM" with a white rectangle
	endif

.loadpal:
		moveq	#palid_SegaBG,d0
		bsr.w	colorset2	; load Sega logo palette
		move.w	#-$A,(clchgcnt).w
		move.w	#0,(clchgtim).w
		move.w	#0,(clchgcnt1+$12).w
		move.w	#0,(clchgcnt1+$10).w
		enable_display

Sega_WaitPal:
		move.b	#2,(int_flg).w
		bsr.w	sync
		bsr.w	lclchg
		bne.s	Sega_WaitPal

		move.b	#sfx_Sega,d0
		bsr.w	soundset	; play "SEGA" sound
		move.b	#$14,(int_flg).w
		bsr.w	sync
		move.w	#30,(waittimer).w

Sega_WaitEnd:
		move.b	#2,(int_flg).w
		bsr.w	sync
		tst.w	(waittimer).w
		beq.s	Sega_GotoTitle
		andi.b	#btnStart,(v_jpadpress1).w ; is Start button pressed?
		beq.s	Sega_WaitEnd	; if not, branch

Sega_GotoTitle:
		move.b	#advamd,(gmmode).w ; go to title screen
		rts
