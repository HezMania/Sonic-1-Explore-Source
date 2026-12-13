; ===========================================================================
; COLI.ASM
; Original file date 1991-04-27, ROM range 01B59A-01B903 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original COLI.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [COLI.ASM:25] しゃがみパターン
;     "crouching pattern"
;     (annotates: cmpi.b #57,patno(a0): shrinks the hitbox when ducking)
; [COLI.ASM:122] エネミー死ぬし プレイヤーも死ぬ
;     "The enemy dies, and the player dies too"
;     (annotates: type $00 (*$00 at 121): enemy, so either side can die)
; [COLI.ASM:124] プレイヤーのみ死ぬ
;     "Only the player dies"
;     (annotates: type $80 (harmful))
; [COLI.ASM:126] アイテム取る
;     "Take item"
;     (annotates: type $40)
; [COLI.ASM:127] リング取る
;     "Take ring"
;     (annotates: also $40. The comment list omits $c0, which the code handles at 131-132 (pcolspecial).)



; ---- begin _incObj/sub ReactToItem.asm
; ---------------------------------------------------------------------------
; Subroutine to react to obColType(a0)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


pcol:	; disasm: ReactToItem
		nop	
		move.w	xposi(a0),d2	; load Sonic's x-axis position
		move.w	yposi(a0),d3	; load Sonic's y-axis position
		subq.w	#8,d2
		moveq	#0,d5
		move.b	sprvs(a0),d5	; load Sonic's height
		subq.b	#3,d5
		sub.w	d5,d3
		cmpi.b	#fr_Duck,patno(a0) ; is Sonic ducking?
		bne.s	.notducking	; if not, branch
		addi.w	#$C,d3
		moveq	#$A,d5

.notducking:
		move.w	#$10,d4
		add.w	d5,d5
		lea	(v_lvlobjspace).w,a1 ; set object RAM start address
		move.w	#(v_lvlobjend-v_lvlobjspace)/$40-1,d6

.loop:
		tst.b	actflg(a1)
		bpl.s	.next
		move.b	colino(a1),d0 ; load collision type
		bne.s	.proximity	; if nonzero, branch

.next:
		lea	actwide(a1),a1	; next object RAM
		dbf	d6,.loop	; repeat $5F more times

		moveq	#0,d0
		rts
; ===========================================================================
.sizes:		;   width, height
		dc.b  $14, $14		; $01
		dc.b   $C, $14		; $02
		dc.b  $14,  $C		; $03
		dc.b	4, $10		; $04
		dc.b   $C, $12		; $05
		dc.b  $10, $10		; $06
		dc.b	6,   6		; $07
		dc.b  $18,  $C		; $08
		dc.b   $C, $10		; $09
		dc.b  $10,  $C		; $0A
		dc.b	8,   8		; $0B
		dc.b  $14, $10		; $0C
		dc.b  $14,   8		; $0D
		dc.b   $E,  $E		; $0E
		dc.b  $18, $18		; $0F
		dc.b  $28, $10		; $10
		dc.b  $10, $18		; $11
		dc.b	8, $10		; $12
		dc.b  $20, $70		; $13
		dc.b  $40, $20		; $14
		dc.b  $80, $20		; $15
		dc.b  $20, $20		; $16
		dc.b	8,   8		; $17
		dc.b	4,   4		; $18
		dc.b  $20,   8		; $19
		dc.b   $C,  $C		; $1A
		dc.b	8,   4		; $1B
		dc.b  $18,   4		; $1C
		dc.b  $28,   4		; $1D
		dc.b	4,   8		; $1E
		dc.b	4, $18		; $1F
		dc.b	4, $28		; $20
		dc.b	4, $20		; $21
		dc.b  $18, $18		; $22
		dc.b   $C, $18		; $23
		dc.b  $48,   8		; $24
; ===========================================================================

.proximity:
		andi.w	#$3F,d0
		add.w	d0,d0
		lea	.sizes-2(pc,d0.w),a2
		moveq	#0,d1
		move.b	(a2)+,d1
		move.w	xposi(a1),d0
		sub.w	d1,d0
		sub.w	d2,d0
		bcc.s	.outsidex	; branch if not touching
		add.w	d1,d1
		add.w	d1,d0
		bcs.s	.withinx	; branch if touching
		bra.w	.next
; ===========================================================================

.outsidex:
		cmp.w	d4,d0
		bhi.w	.next

.withinx:
		moveq	#0,d1
		move.b	(a2)+,d1
		move.w	yposi(a1),d0
		sub.w	d1,d0
		sub.w	d3,d0
		bcc.s	.outsidey	; branch if not touching
		add.w	d1,d1
		add.w	d0,d1
		bcs.s	.withiny	; branch if touching
		bra.w	.next
; ===========================================================================

.outsidey:
		cmp.w	d5,d0
		bhi.w	.next

.withiny:
.chktype:
		move.b	colino(a1),d1 ; load collision type
		andi.b	#$C0,d1		; is obColType $40 or higher?
		beq.w	React_Enemy	; if not, branch
		cmpi.b	#$C0,d1		; is obColType $C0 or higher?
		beq.w	React_Special	; if yes, branch
		tst.b	d1		; is obColType $80-$BF?
		bmi.w	React_ChkHurt	; if yes, branch

; obColType is $40-$7F (powerups)

		move.b	colino(a1),d0
		andi.b	#$3F,d0
		cmpi.b	#6,d0		; is collision type $46 ?
		beq.s	React_Monitor	; if yes, branch
		cmpi.w	#90,nocolitimer(a0)	; is Sonic invincible?
		bhs.w	.invincible	; if yes, branch
		addq.b	#2,r_no0(a1) ; advance the object's routine counter

.invincible:
		rts
; ===========================================================================

React_Monitor:
		tst.w	yspeed(a0)	; is Sonic moving upwards?
		bpl.s	.movingdown	; if not, branch

		move.w	yposi(a0),d0
		subi.w	#$10,d0
		cmp.w	yposi(a1),d0
		blo.s	.donothing
		neg.w	yspeed(a0)	; reverse Sonic's vertical speed
		move.w	#-$180,yspeed(a1)
		tst.b	r_no1(a1)
		bne.s	.donothing
		addq.b	#4,r_no1(a1) ; advance the monitor's routine counter
		rts
; ===========================================================================

.movingdown:
		cmpi.b	#id_Roll,mstno(a0) ; is Sonic rolling/jumping?
		bne.s	.donothing
		neg.w	yspeed(a0)	; reverse Sonic's y-motion
		addq.b	#2,r_no0(a1) ; advance the monitor's routine counter

.donothing:
		rts
; ===========================================================================

React_Enemy:
		tst.b	(plpower_m).w	; is Sonic invincible?
		bne.s	.donthurtsonic	; if yes, branch
		cmpi.b	#id_Roll,mstno(a0) ; is Sonic rolling/jumping?
		bne.w	React_ChkHurt	; if not, branch

.donthurtsonic:
		tst.b	colicnt(a1)
		beq.s	.breakenemy

		neg.w	xspeed(a0)	; repel Sonic
		neg.w	yspeed(a0)
		asr.w	xspeed(a0)
		asr.w	yspeed(a0)
		move.b	#0,colino(a1)
		subq.b	#1,colicnt(a1)
		bne.s	.flagnotclear
		bset	#7,cddat(a1)

.flagnotclear:
		rts
; ===========================================================================

.breakenemy:
		bset	#7,cddat(a1)
		moveq	#0,d0
		move.w	(emyscorecnt).w,d0
		addq.w	#2,(emyscorecnt).w ; add 2 to item bonus counter
		cmpi.w	#6,d0
		blo.s	.bonusokay
		moveq	#6,d0		; max bonus is lvl6

.bonusokay:
		move.w	d0,objoff_3E(a1)
		move.w	.points(pc,d0.w),d0
		cmpi.w	#$20,(emyscorecnt).w ; have 16 enemies been destroyed?
		blo.s	.lessthan16	; if not, branch
		move.w	#1000,d0	; fix bonus to 10000
		move.w	#$A,objoff_3E(a1)

.lessthan16:
		bsr.w	scoreup
		_move.b	#yarare_act,actno(a1) ; change object to explosion
		move.b	#0,r_no0(a1)
		tst.w	yspeed(a0)
		bmi.s	.bouncedown
		move.w	yposi(a0),d0
		cmp.w	yposi(a1),d0
		bhs.s	.bounceup
		neg.w	yspeed(a0)
		rts
; ===========================================================================

.bouncedown:
		addi.w	#$100,yspeed(a0)
		rts

.bounceup:
		subi.w	#$100,yspeed(a0)
		rts

.points:	dc.w 10, 20, 50, 100	; points awarded div 10

; ===========================================================================

React_Caterkiller:
		bset	#7,cddat(a1)

React_ChkHurt:
		tst.b	(plpower_m).w	; is Sonic invincible?
		beq.s	.notinvincible	; if not, branch

.isflashing:
		moveq	#-1,d0
		rts
; ===========================================================================

.notinvincible:
.pcole:				; original name (disasm: React_ChkHurt+$A)
		nop	
		tst.w	nocolitimer(a0)		; is Sonic flashing?
		bne.s	.isflashing	; if yes, branch
		movea.l	a1,a2

; End of function ReactToItem
; continue straight to HurtSonic

; ---------------------------------------------------------------------------
; Hurting Sonic subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


playdamageset:	; disasm: HurtSonic
		tst.b	(plpower_b).w	; does Sonic have a shield?
		bne.s	.hasshield	; if yes, branch
		tst.w	(plring).w	; does Sonic have any rings?
		beq.w	.norings	; if not, branch

		jsr	(actwkchk).l
		bne.s	.hasshield
		_move.b	#flyring_act,actno(a1) ; load bouncing multi rings object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)

.hasshield:
	if CB_Aqualung
		clr.b	(plpower_a).w
	endif
		move.b	#0,(plpower_b).w	; remove shield
		move.b	#4,r_no0(a0)
		bsr.w	jumpcolsub
		bset	#1,cddat(a0)
		move.w	#-$400,yspeed(a0) ; make Sonic bounce away from the object
		move.w	#-$200,xspeed(a0)
		btst	#6,cddat(a0)	; is Sonic underwater?
		beq.s	.isdry		; if not, branch

		move.w	#-$200,yspeed(a0) ; slower bounce
		move.w	#-$100,xspeed(a0)

.isdry:
		move.w	xposi(a0),d0
		cmp.w	xposi(a2),d0
		blo.s	.isleft		; if Sonic is left of the object, branch
		neg.w	xspeed(a0)	; if Sonic is right of the object, reverse

.isleft:
		move.w	#0,mspeed(a0)
		move.b	#id_Hurt,mstno(a0)
		move.w	#120,nocolitimer(a0)	; set temp invincible time to 2 seconds
	if FixBugs
		move.w	#sfx_HitSpikes,d0
		cmpi.b	#toge_act,actno(a2)	; was damage caused by spikes?
		beq.s	.sound
		cmpi.b	#yari_act,actno(a2)	; was damage caused by LZ harpoon?
		beq.s	.sound
		move.w	#sfx_Death,d0
	else
		; This is bugged: the harpoon will never play the spike sound!
		move.w	#sfx_Death,d0
		cmpi.b	#toge_act,actno(a2)	; was damage caused by spikes?
		bne.s	.sound
		cmpi.b	#yari_act,actno(a2)	; was damage caused by LZ harpoon?
		bne.s	.sound
		move.w	#sfx_HitSpikes,d0
	endif

.sound:
		jsr	(soundset).l
		moveq	#-1,d0
		rts
; ===========================================================================

.norings:
		tst.w	(debugflag).w	; is debug mode cheat on?
		bne.w	.hasshield	; if yes, branch

; ---------------------------------------------------------------------------
; Subroutine to kill Sonic
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


playdieset:	; disasm: KillSonic
		tst.w	(editmode).w	; is debug mode active?
		bne.s	.dontdie	; if yes, branch
	if CB_Aqualung
		clr.b	(plpower_a).w
	endif
		move.b	#0,(plpower_m).w	; remove invincibility
		move.b	#6,r_no0(a0)
		bsr.w	jumpcolsub
		bset	#1,cddat(a0)
		move.w	#-$700,yspeed(a0)
		move.w	#0,xspeed(a0)
		move.w	#0,mspeed(a0)
	if (FixBugs=0)|CB_DebugRevive
		; Leftover line from the prototype, where objoff_38 was used to respawn Sonic at his last y position.
		; sticktoconvex gets overwritten with the high byte of Sonic's y position.
		; It is made redundant as Sonic doesn't react to solids when he dies.
		; It was removed in the CENSOR prototype of Sonic 2 onwards.
		move.w	yposi(a0),yposi_m(a0)
	endif
		move.b	#id_Death,mstno(a0)
		bset	#7,sproffset(a0)
	if FixBugs
		move.w	#sfx_HitSpikes,d0 ; play spikes death sound
		cmpi.b	#toge_act,actno(a2)	; check if you were killed by spikes
		beq.s	.sound
		cmpi.b	#yari_act,actno(a2)	; check if you were killed by a harpoon
		beq.s	.sound
		move.w	#sfx_Death,d0	; play normal death sound
	else
		; This fails to check for the harpoon object.
		move.w	#sfx_Death,d0	; play normal death sound
		cmpi.b	#toge_act,actno(a2)	; check if you were killed by spikes
		bne.s	.sound
		move.w	#sfx_HitSpikes,d0 ; play spikes death sound
	endif

.sound:
		jsr	(soundset).l

.dontdie:
		moveq	#-1,d0
		rts
; End of function KillSonic


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


React_Special:
		move.b	colino(a1),d1
		andi.b	#$3F,d1
		cmpi.b	#$B,d1		; is collision type $CB ?
		beq.s	.caterkiller	; if yes, branch
		cmpi.b	#$C,d1		; is collision type $CC ?
		beq.s	.yadrin		; if yes, branch
		cmpi.b	#$17,d1		; is collision type $D7 ?
		beq.s	.D7orE1		; if yes, branch
		cmpi.b	#$21,d1		; is collision type $E1 ?
		beq.s	.D7orE1		; if yes, branch
		rts
; ===========================================================================

.caterkiller:
		bra.w	React_Caterkiller
; ===========================================================================

.yadrin:
		sub.w	d0,d5
		cmpi.w	#8,d5
		bhs.s	.normalenemy
		move.w	xposi(a1),d0
		subq.w	#4,d0
		btst	#0,cddat(a1)
		beq.s	.noflip
		subi.w	#$10,d0

.noflip:
		sub.w	d2,d0
		bcc.s	.loc_1B13C
		addi.w	#$18,d0
		bcs.s	.loc_1B140
		bra.s	.normalenemy
; ===========================================================================

.loc_1B13C:
		cmp.w	d4,d0
		bhi.s	.normalenemy

.loc_1B140:
		bra.w	React_ChkHurt
; ===========================================================================

.normalenemy:
		bra.w	React_Enemy
; ===========================================================================

.D7orE1:
		addq.b	#1,colicnt(a1)
		rts
; End of function React_Special

; ---- end _incObj/sub ReactToItem.asm
