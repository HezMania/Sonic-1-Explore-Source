; ---------------------------------------------------------------------------
; Animation script - Sonic
; ---------------------------------------------------------------------------
playchg:	; disasm: Ani_Sonic

ptr_Walk:	dc.w plchg00-playchg
ptr_Run:	dc.w plchg01-playchg
ptr_Roll:	dc.w plchg02-playchg
ptr_Roll2:	dc.w plchg03-playchg
ptr_Push:	dc.w plchg04-playchg
ptr_Wait:	dc.w plchg05-playchg
ptr_Balance:	dc.w plchg06-playchg
ptr_LookUp:	dc.w plchg07-playchg
ptr_Duck:	dc.w plchg08-playchg
ptr_Warp1:	dc.w plchg09-playchg
ptr_Warp2:	dc.w plchg10-playchg
ptr_Warp3:	dc.w plchg11-playchg
ptr_Warp4:	dc.w plchg12-playchg
ptr_Stop:	dc.w plchg13-playchg
ptr_Float1:	dc.w plchg14-playchg
ptr_Float2:	dc.w plchg15-playchg
ptr_Spring:	dc.w plchg16-playchg
ptr_Hang:	dc.w plchg17-playchg
ptr_Leap1:	dc.w plchg18-playchg
ptr_Leap2:	dc.w plchg19-playchg
ptr_Surf:	dc.w plchg20-playchg
ptr_GetAir:	dc.w plchg21-playchg
ptr_Burnt:	dc.w plchg22-playchg
ptr_Drown:	dc.w plchg23-playchg
ptr_Death:	dc.w plchg24-playchg
ptr_Shrink:	dc.w plchg25-playchg
ptr_Hurt:	dc.w plchg26-playchg
ptr_WaterSlide:	dc.w plchg27-playchg
ptr_Null:	dc.w plchg28-playchg
ptr_Float3:	dc.w plchg29-playchg
ptr_Float4:	dc.w plchg30-playchg
	if CB_ApexCurl
ptr_StandJump:	dc.w plchgsj-playchg	; Code Book: the old table's ";stand jump"
	endif

; [PLAYER.ASM:1992] 走りパターン (running)
plchg00:	dc.b $FF, fr_Walk13, fr_Walk14,	fr_Walk15, fr_Walk16, fr_Walk11, fr_Walk12, afEnd	; disasm: SonAni_Walk
		even
; [PLAYER.ASM:1996] 高速走りパターン (fast running)
plchg01:	dc.b $FF,  fr_Run11,  fr_Run12,  fr_Run13,  fr_Run14,     afEnd,     afEnd, afEnd	; disasm: SonAni_Run
		even
; [PLAYER.ASM:2000] 回転パターン (rolling)
plchg02:	dc.b $FE,  fr_Roll1,  fr_Roll2,  fr_Roll3,  fr_Roll4,  fr_Roll5,     afEnd, afEnd	; disasm: SonAni_Roll
		even
; [PLAYER.ASM:2004] 高速回転パターン (fast rolling)
plchg03:	dc.b $FE,  fr_Roll1,  fr_Roll2,  fr_Roll5,  fr_Roll3,  fr_Roll4,  fr_Roll5, afEnd	; disasm: SonAni_Roll2
		even
; [PLAYER.ASM:2009] 押し歩きパターン (pushing walk)
plchg04:	dc.b $FD,  fr_Push1,  fr_Push2,  fr_Push3,  fr_Push4,     afEnd,     afEnd, afEnd	; disasm: SonAni_Push
		even
; [PLAYER.ASM:2014] 立ちパターン (standing)
plchg05:	dc.b $17, fr_Stand, fr_Stand, fr_Stand, fr_Stand, fr_Stand, fr_Stand, fr_Stand, fr_Stand, fr_Stand	; disasm: SonAni_Wait
		dc.b fr_Stand, fr_Stand, fr_Stand, fr_Wait2, fr_Wait1, fr_Wait1, fr_Wait1, fr_Wait2, fr_Wait3, afBack, 2
		even
; [PLAYER.ASM:2019] バランスパターン (balance)
plchg06:	dc.b $1F, fr_Balance1, fr_Balance2, afEnd	; disasm: SonAni_Balance
		even
; [PLAYER.ASM:2023] 上向きパターン (facing up)
plchg07:	dc.b $3F, fr_LookUp, afEnd	; disasm: SonAni_LookUp
		even
; [PLAYER.ASM:2027] しゃがみパターン (crouching)
plchg08:	dc.b $3F, fr_Duck, afEnd	; disasm: SonAni_Duck
		even
; [PLAYER.ASM:2032-2044] 回転バウンドパターン 0/45/90/135ﾟ (spinning-bounce pattern (4 angles))
plchg09:	dc.b $3F, fr_Warp1, afEnd	; disasm: SonAni_Warp1
		even
; [PLAYER.ASM:2032-2044] 回転バウンドパターン 0/45/90/135ﾟ (spinning-bounce pattern (4 angles))
plchg10:	dc.b $3F, fr_Warp2, afEnd	; disasm: SonAni_Warp2
		even
; [PLAYER.ASM:2032-2044] 回転バウンドパターン 0/45/90/135ﾟ (spinning-bounce pattern (4 angles))
plchg11:	dc.b $3F, fr_Warp3, afEnd	; disasm: SonAni_Warp3
		even
; [PLAYER.ASM:2032-2044] 回転バウンドパターン 0/45/90/135ﾟ (spinning-bounce pattern (4 angles))
plchg12:	dc.b $3F, fr_Warp4, afEnd	; disasm: SonAni_Warp4
		even
; [PLAYER.ASM:2048] ストップパターン (stop (skid))
plchg13:	dc.b 7,	fr_Stop1, fr_Stop2, afEnd	; disasm: SonAni_Stop
		even
; [PLAYER.ASM:2053] 空中落下パターン (mid-air fall)
plchg14:	dc.b 7,	fr_Float1, fr_Float4, afEnd	; disasm: SonAni_Float1
		even
; [PLAYER.ASM:2057] 空中落下パターン (mid-air fall)
plchg15:	dc.b 7,	fr_Float1, fr_Float2, fr_Float5, fr_Float3, fr_Float6, afEnd	; disasm: SonAni_Float2
		even
; [PLAYER.ASM:2061] バネジャンプパターン (spring jump)
plchg16:	dc.b $2F, fr_Spring, afChange, id_Walk	; disasm: SonAni_Spring
		even
; [PLAYER.ASM:2066] つかみパターン (grabbing)
plchg17:	dc.b 4,	fr_Hang1, fr_Hang2, afEnd	; disasm: SonAni_Hang
		even
; [PLAYER.ASM:2070] アイテム取りパターン (item-get)
plchg18:	dc.b $F, fr_Leap1, fr_Leap1, fr_Leap1,	afBack, 1	; disasm: SonAni_Leap1
		even
; [PLAYER.ASM:2074] ゾーンクリアパターン (zone clear)
plchg19:	dc.b $F, fr_Leap1, fr_Leap2, afBack, 1	; disasm: SonAni_Leap2
		even
; [PLAYER.ASM:2078] スケボーパターン (skateboard)
plchg20:	dc.b $3F, fr_Surf, afEnd	; disasm: SonAni_Surf
		even
; [PLAYER.ASM:2082] 息を吸うパターン (breathing in)
plchg21:	dc.b $B, fr_GetAir, fr_GetAir, fr_Walk15, fr_Walk16, afChange, id_Walk	; disasm: SonAni_GetAir
		even
; [PLAYER.ASM:2088] 炎のダメージパターン (fire damage)
plchg22:	dc.b $20, fr_Burnt, afEnd	; disasm: SonAni_Burnt
		even
; [PLAYER.ASM:2092] 水中のダメージパターン (underwater damage)
plchg23:	dc.b $2F, fr_Drown, afEnd	; disasm: SonAni_Drown
		even
; [PLAYER.ASM:2096] 通常のダメージパターン (normal damage)
plchg24:	dc.b 3,	fr_Death, afEnd	; disasm: SonAni_Death
		even
; [PLAYER.ASM:2100] 死にパターン (death)
plchg25:	dc.b 3,	fr_Shrink1, fr_Shrink2, fr_Shrink3, fr_Shrink4, fr_Shrink5, fr_Null, afBack, 1	; disasm: SonAni_Shrink
		even
; [PLAYER.ASM:2104] ダメージパターン (damage)
plchg26:	dc.b 3,	fr_Injury, afEnd	; disasm: SonAni_Hurt
		even
; [PLAYER.ASM:2108] すべるパターン (sliding)
plchg27:	; disasm: SonAni_WaterSlide
		dc.b 7, fr_Injury, fr_WaterSlide, afEnd
		even
plchg28:	dc.b $77, fr_Null, afChange, id_Walk	; disasm: SonAni_Null
		even
; [PLAYER.ASM:2115] 空中落下パターン (mid-air fall)
plchg29:	dc.b 3,	fr_Float1, fr_Float2, fr_Float5, fr_Float3, fr_Float6, afEnd	; disasm: SonAni_Float3
		even
plchg30:	dc.b 3,	fr_Float1, afChange, id_Walk	; disasm: SonAni_Float4
		even
	if CB_ApexCurl
; Code Book: ";stand jump" from the old animation table after PLAYER.ASM's end
; (frames 08,10,10,10,10): frame 8 for nine frames, then hold frame 10.
plchgsj:	dc.b 8, fr_Walk13, fr_Walk15, fr_Walk15, fr_Walk15, fr_Walk15, afBack, 1
		even
	endif

id_Walk:	equ (ptr_Walk-playchg)/2	; 0
id_Run:		equ (ptr_Run-playchg)/2	; 1
id_Roll:	equ (ptr_Roll-playchg)/2	; 2
id_Roll2:	equ (ptr_Roll2-playchg)/2	; 3
id_Push:	equ (ptr_Push-playchg)/2	; 4
id_Wait:	equ (ptr_Wait-playchg)/2	; 5
id_Balance:	equ (ptr_Balance-playchg)/2	; 6
id_LookUp:	equ (ptr_LookUp-playchg)/2	; 7
id_Duck:	equ (ptr_Duck-playchg)/2	; 8
id_Warp1:	equ (ptr_Warp1-playchg)/2	; 9
id_Warp2:	equ (ptr_Warp2-playchg)/2	; $A
id_Warp3:	equ (ptr_Warp3-playchg)/2	; $B
id_Warp4:	equ (ptr_Warp4-playchg)/2	; $C
id_Stop:	equ (ptr_Stop-playchg)/2	; $D
id_Float1:	equ (ptr_Float1-playchg)/2	; $E
id_Float2:	equ (ptr_Float2-playchg)/2	; $F
id_Spring:	equ (ptr_Spring-playchg)/2	; $10
id_Hang:	equ (ptr_Hang-playchg)/2	; $11
id_Leap1:	equ (ptr_Leap1-playchg)/2	; $12
id_Leap2:	equ (ptr_Leap2-playchg)/2	; $13
id_Surf:	equ (ptr_Surf-playchg)/2	; $14
id_GetAir:	equ (ptr_GetAir-playchg)/2	; $15
id_Burnt:	equ (ptr_Burnt-playchg)/2	; $16
id_Drown:	equ (ptr_Drown-playchg)/2	; $17
id_Death:	equ (ptr_Death-playchg)/2	; $18
id_Shrink:	equ (ptr_Shrink-playchg)/2	; $19
id_Hurt:	equ (ptr_Hurt-playchg)/2	; $1A
id_WaterSlide:	equ (ptr_WaterSlide-playchg)/2 ; $1B
id_Null:	equ (ptr_Null-playchg)/2	; $1C
id_Float3:	equ (ptr_Float3-playchg)/2	; $1D
id_Float4:	equ (ptr_Float4-playchg)/2	; $1E
	if CB_ApexCurl
id_StandJump:	equ (ptr_StandJump-playchg)/2	; $1F
	endif
