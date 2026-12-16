; Pass 4, recovered experiments. Original resources stay in their normal banks.
    if CB_TestZone
; The menu uses $0600, the old test slot. Reuse the GHZ loader so that the
; Ending can still use its real stage ID. Both positions occur in chapter 28.
CBZoneStart:
        move.l  #$05000EC0,(scralim_left).w
        move.l  #$05000EC0,(scralim_n_left).w
        move.l  #$00000170,(scralim_up).w
        move.l  #$00000170,(scralim_n_up).w
        move.w  #$740,(scra_h_keep).w
        move.w  #$620,d1
        move.w  #$16B,d0
        cmpi.b  #2,(cbTestZoneMode).w
        bne.s   .set
        move.w  #$EE0,d1
        move.w  #$16C,d0
.set:
        move.w  d1,(v_player+xposi).w
        move.w  d0,(v_player+yposi).w
        rts

; Construct only the foreground. The GHZ backdrop references neither chunk
; 5 nor 26, nor blocks 1 and $A. Both block IDs have full-height collision.
; They use the diagnostic X cells already resident in VRAM. No new art.
CBTestMapSet:
        lea     (mapwka).w,a0
        moveq   #7,d1
.row:
        moveq   #15,d0
.clear:
        clr.l   (a0)+
        dbf     d0,.clear
        lea     $40(a0),a0
        dbf     d1,.row
        lea     (mapwka+$80+5).w,a0
        moveq   #10,d0
.floor:
        move.b  #5,(a0)+
        dbf     d0,.floor
        move.b  #26,(mapwka+8).w
        move.b  #26,(mapwka+11).w
        move.b  #26,(mapwka+14).w
        lea     (ram00+$800).l,a0
        lea     (ram00+$3200).l,a1
        moveq   #127,d0
.empty:
        clr.l   (a0)+
        clr.l   (a1)+
        dbf     d0,.empty
        lea     (ram00+$900).l,a0
        moveq   #15,d0
.deck:
        move.w  #$2001,(a0)+
        dbf     d0,.deck
        lea     (ram00+$3380).l,a1
        moveq   #2,d1
.patch:
        moveq   #3,d0
.block:
        move.w  #$200A,(a1)+
        dbf     d0,.block
        lea     24(a1),a1
        dbf     d1,.patch
    if CB_TestTerrain
        jsr     (CBGroundBlocks).l
    else
        move.l  #$43E843E9,(blockwk+8).w
        move.l  #$43EA43EB,(blockwk+12).w
        move.l  #$23EC23ED,(blockwk+$50).w
        move.l  #$23EE23EF,(blockwk+$54).w
    endif
        rts

; Demonstration course. Each list needs a preceding sentinel for backtracking.
        dc.w    $FFFF,0,0
CBZoneObjects:
        dc.w    $0540,$0150,$A503
    if CB_EnemyTest
        dc.w    $05B0,$0140,$0200
    endif
    if CB_SwitchDoor
        dc.w    $0660,$0180,$1D00
        dc.w    $06C0,$0170,$0500
    endif
        dc.w    $0700,$0140,$A504
    if CB_TestTerrain&CB_FlashButtons
        dc.w    $0700,$0178,(switch2_act<<8)+$2F
    endif
    if CB_TestTerrain&CB_Goggles
        dc.w    $0740,$0170,$A508
    endif
    if CB_TestTerrain&CB_ShortStars
        dc.w    $0780,$0170,$A505
    endif
        dc.w    $07D0,$0170,$4100
        dc.w    $0810,$0098,$A502
    if CB_Diagonal
        dc.w    $08B0,$0100,$180D
        dc.w    $0980,$0100,$180E
    endif
    if CB_SpikeBridge
        dc.w    $0A40,$0120,$1708
    endif
        dc.w    $0AC0,$0170,$4100
        dc.w    $0B10,$0098,$A502
    if CB_FHole
        dc.w    $0BC0,$0100,$0401
        dc.w    $0C20,$0100,$0402
    endif
    if CB_RollingBall
        dc.w    $0CC0,$0158,$1900
    endif
        dc.w    $0DC0,$0170,$4100
        dc.w    $0E10,$0098,$A502
    if CB_ACTTests
        dc.w    $0E70,$0110,$0600
    endif
    if CB_Scenery
    if CB_SceneryArt
; East start scenery preview. The positions here are test coordinates.
        dc.w    $0E98,$0158,$0683
        dc.w    $0F20,$0128,$0680
        dc.w    $0F40,$0160,$0684
    else
        dc.w    $0F50,$0100,$0680
    endif
    endif
        dc.w    $0F80,$0150,$A503
CBZoneObjectsEnd:
        dc.w    $FFFF,0,0
    endif

    if CB_StageRecorder
; Chapter 17. The original swbuffer is in ROM. Only the test course can
; borrow $FFC000-$FFC3FF, past GHZ block data and before the ROT buffer.
; Keep the first 512 runs rather than overwrite the start of a take.
CBTapeInit:
        clr.w   (swbufcnt).w
        clr.w   (replaycnt).w
        cmpi.b  #1,(cbTapeMode).w
        bne.s   .fresh
        tst.w   (cbTapeEnd).w
        beq.s   .fresh
        move.b  #2,(cbTapeMode).w
        rts
.fresh:
        clr.b   (cbTapeMode).w
        clr.w   (cbTapeEnd).w
        rts

CBTapeInput:
        lea     (cbTape).w,a1
        tst.b   (cbTapeMode).w
        bne.s   .play
        move.w  (cbTapeEnd).w,d0
        adda.w  d0,a1
        move.b  (swdata1).w,d1
        andi.b  #$7F,d1         ; pause and control chords are external
        tst.w   d0
        beq.s   .append
        cmp.b   -2(a1),d1
        bne.s   .append
        cmpi.b  #$FF,-1(a1)
        beq.s   .append
        addq.b  #1,-1(a1)
        rts
.append:
        cmpi.w  #$400,d0
        bhs.s   .finish
        move.b  d1,(a1)+
        clr.b   (a1)
        addq.w  #2,(cbTapeEnd).w
        rts
.play:
        cmpi.b  #2,(cbTapeMode).w
        bne.s   .exit
        move.w  (swbufcnt).w,d0
        cmp.w   (cbTapeEnd).w,d0
        bhs.s   .finish
        adda.w  d0,a1
        move.b  (a1),d1
        move.b  d1,(swdata1).w
        move.b  (replaycnt+1).w,d0
        eor.b   d1,d0
        and.b   d1,d0
        move.b  d0,(v_jpadpress1).w
        move.b  d1,(replaycnt+1).w
        move.b  (replaycnt).w,d0
        cmp.b   1(a1),d0
        beq.s   .advance
        addq.b  #1,(replaycnt).w
        rts
.advance:
        addq.w  #2,(swbufcnt).w
        clr.b   (replaycnt).w
        rts
.finish:
        move.b  #3,(cbTapeMode).w
.exit:
        rts
    endif

    if CB_PlasmaTable
; B7ETC 509-514 gives 4 patterns, 12 locations. Exact X values absent.
; Choose 3 offsets per lane inside the existing random interval [-16,+15].
CBFZTargets:
        dc.w boss_fz_x+$11C,boss_fz_x+$0CD,boss_fz_x+$07E,boss_fz_x+$02F
        dc.w boss_fz_x+$128,boss_fz_x+$0D9,boss_fz_x+$08A,boss_fz_x+$03B
        dc.w boss_fz_x+$134,boss_fz_x+$0E5,boss_fz_x+$096,boss_fz_x+$047
        dc.w boss_fz_x+$11C,boss_fz_x+$0E5,boss_fz_x+$07E,boss_fz_x+$047
    endif

    if CB_SineCater
; IMO 556-569. Keep the chain and its animation cursor. Phase the segments
; from the game clock, avoiding the old tuning dump into live chunk RAM.
CBCaterBob:
        cmpi.b  #8,r_no0(a0)
        bhi.s   .done
        move.b  (gametimer+1).w,d0
        lsl.b   #2,d0
        move.b  r_no0(a0),d1
        subq.b  #2,d1
        lsl.b   #4,d1
        sub.b   d1,d0
        jsr     (sinset).l
        asr.w   #6,d0
        move.b  d0,objoff_29(a0)
        add.w   d0,yposi(a0)
.done:
        jmp     (actionsub).l
    endif
