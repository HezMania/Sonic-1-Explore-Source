; ---------------------------------------------------------------------------
; Animation script - Eggman (SBZ2)
; ---------------------------------------------------------------------------
boss7chg:	dc.w .stand-boss7chg	; disasm: Ani_SEgg
		dc.w .laugh-boss7chg
		dc.w .jump1-boss7chg
		dc.w .intube-boss7chg
		dc.w .running-boss7chg
		dc.w .jump2-boss7chg
		dc.w .starjump-boss7chg
.stand:		dc.b $7E, 0, afEnd
		even
.laugh:		dc.b 6,	1, 2, afEnd
.jump1:		dc.b $E, 3, 4, 4, 0, 0,	0, afEnd
.intube:	dc.b 0,	5, 9, afEnd
.running:	dc.b 6,	7, 4, 8, 4, afEnd
.jump2:		dc.b $F, 4, 3, 3, afEnd
		even
.starjump:	dc.b $7E, 6, afEnd
		even
