; ===========================================================================
; SAVE.ASM
; Original file date 1991-04-28, ROM range 0175DA-017909 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/79 Lamppost.asm
; ---------------------------------------------------------------------------
; Object 79 - lamppost
; ---------------------------------------------------------------------------

save:	; disasm: Lamppost
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Lamp_Index(pc,d0.w),d1
		jsr	Lamp_Index(pc,d1.w)
		jmp	(frameoutchk).l
; ===========================================================================
Lamp_Index:	dc.w Lamp_Main-Lamp_Index
		dc.w Lamp_Blue-Lamp_Index
		dc.w Lamp_Finish-Lamp_Index
		dc.w Lamp_Twirl-Lamp_Index

lamp_origX = objoff_30		; original x-axis position
lamp_origY = objoff_32		; original y-axis position
lamp_time = objoff_36		; length of time to twirl the lamp
; ===========================================================================

Lamp_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#savepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Lamppost,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#8,sprhsize(a0)
		move.b	#5,sprpri(a0)
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		bclr	#7,2(a2,d0.w)
		btst	#0,2(a2,d0.w)
		bne.s	.red
		move.b	(plflag).w,d1
		andi.b	#$7F,d1
		move.b	userflag(a0),d2 ; get lamppost number
		andi.b	#$7F,d2
		cmp.b	d2,d1		; is this a "new" lamppost?
		blo.s	Lamp_Blue	; if yes, branch

.red:
		bset	#0,2(a2,d0.w)
		move.b	#4,r_no0(a0) ; goto Lamp_Finish next
		move.b	#3,patno(a0)	; use red lamppost frame
		rts
; ===========================================================================

Lamp_Blue:	; Routine 2
		tst.w	(editmode).w	; is debug mode being used?
		bne.w	.donothing	; if yes, branch
		tst.b	(playerflag).w
		bmi.w	.donothing
		move.b	(plflag).w,d1
		andi.b	#$7F,d1
		move.b	userflag(a0),d2
		andi.b	#$7F,d2
		cmp.b	d2,d1		; is this a "new" lamppost?
		blo.s	.chkhit		; if yes, branch
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		bset	#0,2(a2,d0.w)
		move.b	#4,r_no0(a0)
		move.b	#3,patno(a0)
		bra.w	.donothing
; ===========================================================================

.chkhit:
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		addq.w	#8,d0
		cmpi.w	#$10,d0
		bhs.w	.donothing
		move.w	(v_player+yposi).w,d0
		sub.w	yposi(a0),d0
		addi.w	#$40,d0
		cmpi.w	#$68,d0
		bhs.s	.donothing

		move.w	#sfx_Lamppost,d0
		jsr	(soundset).l	; play lamppost sound
		addq.b	#2,r_no0(a0)
		jsr	(actwkchk).l
		bne.s	.fail
		_move.b	#save_act,actno(a1)	; load twirling lamp object
		move.b	#6,r_no0(a1) ; goto Lamp_Twirl next
		move.w	xposi(a0),lamp_origX(a1)
		move.w	yposi(a0),lamp_origY(a1)
		subi.w	#$18,lamp_origY(a1)
		move.l	#savepat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Lamppost,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#8,sprhsize(a1)
		move.b	#4,sprpri(a1)
		move.b	#2,patno(a1)	; use "ball only" frame
		move.w	#$20,lamp_time(a1)

.fail:
		move.b	#1,patno(a0)	; use "post only" frame
		bsr.w	playsave
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		bset	#0,2(a2,d0.w)

.donothing:
		rts
; ===========================================================================

Lamp_Finish:	; Routine 4
		rts
; ===========================================================================

Lamp_Twirl:	; Routine 6
		subq.w	#1,lamp_time(a0) ; decrement timer
		bpl.s	.continue	; if time remains, keep twirling
		move.b	#4,r_no0(a0) ; goto Lamp_Finish next

.continue:
		move.b	direc(a0),d0
		subi.b	#$10,direc(a0)
		subi.b	#$40,d0
		jsr	(sinset).l
		muls.w	#$C00,d1
		swap	d1
		add.w	lamp_origX(a0),d1
		move.w	d1,xposi(a0)
		muls.w	#$C00,d0
		swap	d0
		add.w	lamp_origY(a0),d0
		move.w	d0,yposi(a0)
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to store information when you hit a lamppost
; ---------------------------------------------------------------------------

playsave:	; disasm: Lamp_StoreInfo
		move.b	userflag(a0),(plflag).w 		; lamppost number
		move.b	(plflag).w,(plflag+1).w
		move.w	xposi(a0),(plxposi_s).w			; x-position
		move.w	yposi(a0),(plyposi_s).w			; y-position
		move.w	(plring).w,(plring_s).w 		; rings
		move.b	(plring_f2).w,(plring_f2_s).w 	; lives
		move.l	(pltime).w,(pltime_s).w 		; time
		move.b	(zone_flag).w,(zone_flag_s).w	; routine counter for dynamic level mod
		move.w	(scralim_down).w,(scralim_down_s).w 	; lower y-boundary of level
		move.w	(scra_h_posit).w,(scra_h_posit_s).w 	; screen x-position
		move.w	(scra_v_posit).w,(scra_v_posit_s).w 	; screen y-position
		move.w	(scrb_h_posit).w,(scrb_h_posit_s).w	; bg position
		move.w	(scrb_v_posit).w,(scrb_v_posit_s).w 	; bg position
		move.w	(scrc_h_posit).w,(scrc_h_posit_s).w 	; bg position
		move.w	(scrc_v_posit).w,(scrc_v_posit_s).w 	; bg position
		move.w	(scrz_h_posit).w,(scrz_h_posit_s).w 	; bg position
		move.w	(scrz_v_posit).w,(scrz_v_posit_s).w 	; bg position
		move.w	(waterposi_m).w,(waterposi_m_s).w 	; water height
		move.b	(water_flag).w,(water_flag_s).w	; rountine counter for water
		move.b	(waterflag).w,(waterflag_s).w 	; water direction
		rts

; ---------------------------------------------------------------------------
; Subroutine to load stored info when you start a level from a lamppost
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


playload:	; disasm: Lamp_LoadInfo
		move.b	(plflag+1).w,(plflag).w
		move.w	(plxposi_s).w,(v_player+xposi).w
		move.w	(plyposi_s).w,(v_player+yposi).w
		move.w	(plring_s).w,(plring).w
		move.b	(plring_f2_s).w,(plring_f2).w
	if CB_SaveRings=0
		clr.w	(plring).w
		clr.b	(plring_f2).w
	endif
		move.l	(pltime_s).w,(pltime).w
		move.b	#59,(v_timecent).w
		subq.b	#1,(v_timesec).w
		move.b	(zone_flag_s).w,(zone_flag).w
		move.b	(water_flag_s).w,(water_flag).w
		move.w	(scralim_down_s).w,(scralim_down).w
		move.w	(scralim_down_s).w,(scralim_n_down).w
		move.w	(scra_h_posit_s).w,(scra_h_posit).w
		move.w	(scra_v_posit_s).w,(scra_v_posit).w
		move.w	(scrb_h_posit_s).w,(scrb_h_posit).w
		move.w	(scrb_v_posit_s).w,(scrb_v_posit).w
		move.w	(scrc_h_posit_s).w,(scrc_h_posit).w
		move.w	(scrc_v_posit_s).w,(scrc_v_posit).w
		move.w	(scrz_h_posit_s).w,(scrz_h_posit).w
		move.w	(scrz_v_posit_s).w,(scrz_v_posit).w
		cmpi.b	#id_LZ,(stageno).w	; is this Labyrinth Zone?
		bne.s	.notlabyrinth	; if not, branch

		move.w	(waterposi_m_s).w,(waterposi_m).w
		move.b	(water_flag_s).w,(water_flag).w
		move.b	(waterflag_s).w,(waterflag).w

.notlabyrinth:
		tst.b	(plflag).w
		bpl.s	locret_170F6
		move.w	(plxposi_s).w,d0
		subi.w	#$A0,d0
		move.w	d0,(scralim_left).w

locret_170F6:
		rts

; ---- end _incObj/79 Lamppost.asm
savepat:	include	"_maps/Lamppost.asm"	; disasm: Map_Lamp
