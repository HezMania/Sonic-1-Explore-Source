; ===========================================================================
; INT.ASM
; Original file date 1991-04-29, ROM range 000B10-0011B5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ===========================================================================
; ---------------------------------------------------------------------------
; Vertical interrupt
; ---------------------------------------------------------------------------

; loc_B10:
v_int:	; disasm: VBlank
		movem.l	d0-a6,-(sp)
		tst.b	(int_flg).w
		beq.s	VBla_00
		move.w	(vdp_control_port).l,d0
		move.l	#$40000010,(vdp_control_port).l
		move.l	(vscroll).w,(vdp_data_port).l ; send screen y-axis pos. to VSRAM
		btst	#6,(mdstatus).w ; is Megadrive PAL?
		beq.s	.notPAL		; if not, branch

		move.w	#$700,d0
.waitPAL:
		dbf	d0,.waitPAL ; wait here in a loop doing nothing for a while...

.notPAL:
		move.b	(int_flg).w,d0
		move.b	#0,(int_flg).w
		move.w	#1,(hintflag).w
		andi.w	#$3E,d0
		move.w	VBla_Index(pc,d0.w),d0
		jsr	VBla_Index(pc,d0.w)

VBla_Music:
		jsr	(sound).l

inte:	; disasm: VBla_Exit
		addq.l	#1,(systemtimer).w
		movem.l	(sp)+,d0-a6
		rte	
; ===========================================================================
VBla_Index:	dc.w VBla_00-VBla_Index	; (lag frame)
		dc.w VBla_02-VBla_Index	; Sega Screen
		dc.w VBla_04-VBla_Index	; Title Screen, Credits
		dc.w VBla_06-VBla_Index	; (unused)
		dc.w VBla_08-VBla_Index	; Levels
		dc.w VBla_0A-VBla_Index	; Special Stage
		dc.w VBla_0C-VBla_Index	; Title Cards
		dc.w VBla_0E-VBla_Index	; (unused)
		dc.w VBla_10-VBla_Index	; Paused
		dc.w VBla_12-VBla_Index	; Palette Fade
		dc.w VBla_14-VBla_Index	; Sega Screen PCM
		dc.w VBla_16-VBla_Index	; Continue Screen
		dc.w VBla_18-VBla_Index	; Ending Sequence
; ===========================================================================

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 00 - Lag frame (VBlank occured before call to WaitForVBla)
; ---------------------------------------------------------------------------

; loc_B88:
VBla_00:
		cmpi.b	#$80+gamemd,(gmmode).w
		beq.s	.islevel
		cmpi.b	#gamemd,(gmmode).w ; is game on a level?
		bne.w	VBla_Music	; if not, branch

.islevel:
		cmpi.b	#id_LZ,(stageno).w ; is level LZ ?
		bne.w	VBla_Music	; if not, branch

		move.w	(vdp_control_port).l,d0
		btst	#6,(mdstatus).w ; is Megadrive PAL?
		beq.s	.notPAL		; if not, branch

		move.w	#$700,d0
.waitPAL:
		dbf	d0,.waitPAL

.notPAL:
		move.w	#1,(hintflag).w ; set HBlank flag
		stopZ80
		waitZ80
		tst.b	(waterflag).w	; is water above top of screen?
		bne.s	.waterabove 	; if yes, branch

		writeCRAM	colorwk,0
		bra.s	.waterbelow

.waterabove:
		writeCRAM	colorwk3,0

.waterbelow:
		move.w	(hintposi).w,(a5)
		startZ80
		bra.w	VBla_Music

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 02 - Sega Screen
; ---------------------------------------------------------------------------

; loc_C32:
VBla_02:
		bsr.w	VBla_StandardTransfers
		; fall-through

; ---------------------------------------------------------------------------
; VBlank 14 - Sega Screen while the PCM sample is playing
; ---------------------------------------------------------------------------

VBla_14:
		tst.w	(waittimer).w
		beq.w	.end
		subq.w	#1,(waittimer).w
.end:
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 04 - Title Screen, Level Select, Credits, "Try Again" screen
; ---------------------------------------------------------------------------

; loc_C44:
VBla_04:
		bsr.w	VBla_StandardTransfers
		bsr.w	scrollwrtadva
		bsr.w	bitdevi2
		tst.w	(waittimer).w
		beq.w	.end
		subq.w	#1,(waittimer).w
.end:
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 06 - Unused
; ---------------------------------------------------------------------------

; loc_C5E:
VBla_06:
		bsr.w	VBla_StandardTransfers
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 10 - While game is paused
; ---------------------------------------------------------------------------

; loc_C64:
VBla_10:
		cmpi.b	#spgamemd,(gmmode).w ; is game on special stage?
		beq.w	VBla_0A		; if yes, branch
		; fall-through...

; ---------------------------------------------------------------------------
; VBlank 08 - Levels
; ---------------------------------------------------------------------------

; loc_C6E:
VBla_08:
		stopZ80
		waitZ80
		bsr.w	swread
		tst.b	(waterflag).w
		bne.s	.waterabove

		writeCRAM	colorwk,0
		bra.s	.waterbelow

.waterabove:
		writeCRAM	colorwk3,0

.waterbelow:
		move.w	(hintposi).w,(a5)

		writeVRAM	hscrollbuff,vram_hscroll
		writeVRAM	sprbuf,vram_sprites
		tst.b	(playwrtflag).w ; has Sonic's sprite changed?
		beq.s	.nochg		; if not, branch

		writeVRAM	playcgwk,ArtTile_Sonic*tile_size ; load new Sonic gfx
		move.b	#0,(playwrtflag).w

.nochg:
		startZ80
		movem.l	(scra_h_posit).w,d0-d7
		movem.l	d0-d7,(scra_h_posiw).w
		movem.l	(scrflaga).w,d0-d1
		movem.l	d0-d1,(scrflagaw).w

		; The following code handles an awkward visual glitch for the LZ water surface.
		; If the surface is near the top of the screen (within 96 pixels), the VDP would not have
		; enough time to do all the transfers in VBla_UpdateScreen before the palette needs to get
		; changed for the water. Without this special check, the water surface would violently flicker
		; whenever it's near the top of the screen. It's a rather dirty workaround, but it works.
		cmpi.b	#96,(v_hbla_line).w		; is LZ water surface within 96 pixels of the top of the screen?
		bhs.s	VBla_UpdateScreen		; if not, do screen updates now
		move.b	#1,(waterflag2).w	; otherwise, we don't have enough time to do them now before HBlank hits, defer updates to then
		addq.l	#4,sp				; skip return address (i.e. postpone updating the sound driver as well)
		bra.w	inte			; go straight back to to the VBlank exit

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to update various screen elements during interrupts.
; Also deducts the generic timer that controls the length of a Demo.
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; Demo_Time:
VBla_UpdateScreen:
		bsr.w	scrollwrt	; update level tiles while screen is moving
		jsr	(efectwrt).l	; updated animated tiles
		jsr	(scoreset).l		; update HUD data
		bsr.w	bitdevi	; run a bit of PLC decompression

		tst.w	(waittimer).w	; is there time left in the generic timer left?
		beq.w	.end			; if not, branch
		subq.w	#1,(waittimer).w	; subtract 1 from time left
.end:
		rts
; End of function VBla_UpdateScreen

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 0A - Special Stages
; ---------------------------------------------------------------------------

VBla_0A:
		stopZ80
		waitZ80
		bsr.w	swread
		writeCRAM	colorwk,0
		writeVRAM	sprbuf,vram_sprites
		writeVRAM	hscrollbuff,vram_hscroll
		startZ80
		bsr.w	spbgcnt
		tst.b	(playwrtflag).w ; has Sonic's sprite changed?
		beq.s	.nochg		; if not, branch

		writeVRAM	playcgwk,ArtTile_Sonic*tile_size ; load new Sonic gfx
		move.b	#0,(playwrtflag).w

.nochg:
		tst.w	(waittimer).w	; is there time left on the demo?
		beq.w	.end	; if not, return
		subq.w	#1,(waittimer).w	; subtract 1 from time left in demo
.end:
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 0C & 18 - While title cards are displayed (Levels and SS Results)
; ---------------------------------------------------------------------------

VBla_0C:
VBla_18:
		stopZ80
		waitZ80
		bsr.w	swread
		tst.b	(waterflag).w
		bne.s	.waterabove

		writeCRAM	colorwk,0
		bra.s	.waterbelow

.waterabove:
		writeCRAM	colorwk3,0

.waterbelow:
		move.w	(hintposi).w,(a5)
		writeVRAM	hscrollbuff,vram_hscroll
		writeVRAM	sprbuf,vram_sprites
		tst.b	(playwrtflag).w
		beq.s	.nochg
		writeVRAM	playcgwk,ArtTile_Sonic*tile_size
		move.b	#0,(playwrtflag).w

.nochg:
		startZ80
		movem.l	(scra_h_posit).w,d0-d7
		movem.l	d0-d7,(scra_h_posiw).w
		movem.l	(scrflaga).w,d0-d1
		movem.l	d0-d1,(scrflagaw).w
		bsr.w	scrollwrt
		jsr	(efectwrt).l
		jsr	(scoreset).l
		bsr.w	bitdevi2
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 0E - Unused
; ---------------------------------------------------------------------------

VBla_0E:
		bsr.w	VBla_StandardTransfers
		addq.b	#1,(intcnt).w ; Unused besides this one write...
		move.b	#$E,(int_flg).w
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 12 - During palette fades
; ---------------------------------------------------------------------------

VBla_12:
		bsr.w	VBla_StandardTransfers
		move.w	(hintposi).w,(a5)
		bra.w	bitdevi2
		

; ===========================================================================
; ---------------------------------------------------------------------------
; VBlank 16 - Continue Screen and Special Stage finish loop
; ---------------------------------------------------------------------------

VBla_16:
		stopZ80
		waitZ80
		bsr.w	swread
		writeCRAM	colorwk,0
		writeVRAM	sprbuf,vram_sprites
		writeVRAM	hscrollbuff,vram_hscroll
		startZ80
		tst.b	(playwrtflag).w
		beq.s	.nochg
		writeVRAM	playcgwk,ArtTile_Sonic*tile_size
		move.b	#0,(playwrtflag).w

.nochg:
		tst.w	(waittimer).w
		beq.w	.end
		subq.w	#1,(waittimer).w

.end:
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to perform standard VRAM transfers (palette, sprites, H-scroll)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; sub_106E:
VBla_StandardTransfers:
		stopZ80
		waitZ80
		bsr.w	swread

		tst.b	(waterflag).w			; is the screen completely underwater?
		bne.s	.underwater			; if yes, branch
		writeCRAM	colorwk,0		; write full regular palette buffer to CRAM
		bra.s	.rest

.underwater:
		writeCRAM	colorwk3,0	; write full water palette buffer to CRAM

.rest:
		writeVRAM	sprbuf,vram_sprites
		writeVRAM	hscrollbuff,vram_hscroll
		startZ80
		rts
; End of function VBla_StandardTransfers

; ===========================================================================
; ---------------------------------------------------------------------------
; Horizontal interrupt (exclusively used for the LZ water palette effect)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


h_int:	; disasm: HBlank
		disable_ints
		tst.w	(hintflag).w		; is palette set to change?
		beq.s	.nochg			; if not, branch
		move.w	#0,(hintflag).w	; clear palette change flag

		movem.l	a0-a1,-(sp)
		lea	(vdp_data_port).l,a1
		lea	(colorwk3).w,a0	; get water palette from RAM
		move.l	#$C0000000,4(a1)	; set VDP to CRAM write
		rept (4*$10)/2			; overwrite full palette (4 rows, 2 colors per move)
			move.l	(a0)+,(a1)	; move water palette to CRAM
		endr
		move.w	#$8A00+223,4(a1)	; reset horizontal interrupt counter
		movem.l	(sp)+,a0-a1

		tst.b	(waterflag2).w	; was frame update delayed by water surface being near the top of the screen?
		bne.s	.delayed_transfer	; if yes, resume transfer now

.nochg:
		rte	
; ===========================================================================

; loc_119E:
.delayed_transfer:
		clr.b	(waterflag2).w	; clear delayed updates flag
		movem.l	d0-a6,-(sp)
		bsr.w	VBla_UpdateScreen	; do all the screen updates that were skipped during VBlank now
		jsr	(sound).l		; update the sound driver
		movem.l	(sp)+,d0-a6
		rte	
