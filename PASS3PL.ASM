; PLAYER.ASM 1277-1488. D3 is the normalised collision angle returned
; by dircol_*. Project velocity on the inward unit normal (-sin,cos).
; v' = v - (3/2)(v.n)n. Use the engine's 8.8 sine table, 32-bit products.
    if CB_NormalBounce
CBTestBounce:
; Earlier profile adds floor rebounds. Settle below 2 px/frame to avoid
; repeated low-energy hops. Leave D3 intact for a conventional landing.
    if CB_EarlyMotion
        btst    #bitB,(cbStartKeys).w
        beq.s   .settle
        btst    #cd_ball,cddat(a0)
        beq.s   .settle
        bsr.s   CBProject
        cmpi.w  #$200,d2
        blt.s   .settle
        bra.s   CBApply
    endif
.settle:
        moveq   #0,d0
        rts

CBReflect:
        bsr.s   CBProject
        tst.w   d2
        bgt.s   CBApply
; Already travelling out of the surface.
        rts
CBProject:
        move.b  d3,d0
        jsr     (sinset).l
        neg.w   d0
        move.w  d0,d2
        muls.w  xspeed(a0),d2
        move.w  d1,d4
        muls.w  yspeed(a0),d4
        add.l   d4,d2
        asr.l   #8,d2
        rts
CBApply:
        move.w  d2,d4
        asr.w   #1,d4
        add.w   d4,d2
        muls.w  d2,d0
        muls.w  d2,d1
        asr.l   #8,d0
        asr.l   #8,d1
        sub.w   d0,xspeed(a0)
        sub.w   d1,yspeed(a0)
        moveq   #1,d0
        rts
    endif

    if CB_OldAnimations
; Chapter 29, old 18-entry table. Keep REV01's frame IDs and its special
; actions for poses the earlier engine lacks. The jump sequence is already
; provided by CB_ApexCurl. Slots 2..9 are selected by speed and angle.
CBOldAnim:
        moveq   #0,d0
        move.b  mstno(a0),d0
        cmpi.b  #id_Stop,d0
        beq.w   .skid
        cmpi.b  #id_Roll2,d0
        bhi.w   .other
        btst    #5,cddat(a0)
        bne.w   .other
        move.w  mspeed(a0),d2
        bpl.s   .speed
        neg.w   d2
.speed:
        move.b  cddat(a0),d1
        andi.b  #1,d1
        cmpi.b  #id_Roll,d0
        bhs.s   .ball
        move.b  direc(a0),d3
        tst.b   d1
        bne.s   .left
        not.b   d3
.left:
        addi.b  #$10,d3
        bpl.s   .upright
        eori.b  #3,d1
.upright:
        lsr.b   #4,d3
        andi.w  #6,d3
        move.w  d2,d0
        lsr.w   #8,d0
        cmpi.w  #63,d0
        bls.s   .lookup
        moveq   #63,d0
.lookup:
        lea     CBSpdPat(pc),a1
        move.b  (a1,d0.w),d0
        add.w   d3,d0
        neg.w   d2
        addi.w  #$800,d2
        bra.s   .delay
.ball:
        moveq   #12,d0
        cmpi.w  #$700,d2
        blo.s   .roll
        addq.w  #1,d0
.roll:
        neg.w   d2
        addi.w  #$400,d2
.delay:
        bpl.s   .positive
        moveq   #0,d2
.positive:
        lsr.w   #8,d2
        bra.s   .play
.skid:
        move.b  cddat(a0),d1
        andi.b  #1,d1
        moveq   #15,d0
        moveq   #7,d2
.play:
        andi.b  #$FC,actflg(a0)
        or.b    d1,actflg(a0)
; Use high-bit private animation IDs so that exiting to normal patchgmain
; always reloads the destination script and clears the cursor.
        move.b  d0,d3
        bset    #7,d3
        cmp.b   obPrevAni(a0),d3
        beq.s   .same
        move.b  d3,obPrevAni(a0)
        clr.b   patcnt(a0)
        clr.b   pattim(a0)
.same:
        subq.b  #1,pattim(a0)
        bpl.s   .done
        move.b  d2,pattim(a0)
        add.w   d0,d0
        lea     CBOldTable(pc),a1
        adda.w  (a1,d0.w),a1
        moveq   #0,d1
        move.b  patcnt(a0),d1
        move.b  (a1,d1.w),d2
        bpl.s   .frame
        clr.b   patcnt(a0)
        cmpi.b  #30,d0
        bne.s   .loop
        move.b  #id_Wait,mstno(a0)
        move.b  #fr_Stand,patno(a0)
        rts
.loop:
        move.b  (a1),d2
.frame:
        move.b  d2,patno(a0)
        addq.b  #1,patcnt(a0)
.done:
        rts
.other:
        jmp     (CBRegularAnim).l
CBSpdPat:
        dc.b    2,2,2,2,2,2,2,3,3,3,3,3,3,3,3,3
        dc.b    3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        dc.b    3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        dc.b    3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
CBOldTable:
        dc.w .still-CBOldTable,.slow-CBOldTable
        dc.w .walk0-CBOldTable,.run0-CBOldTable
        dc.w .walk1-CBOldTable,.run1-CBOldTable
        dc.w .walk2-CBOldTable,.run2-CBOldTable
        dc.w .walk3-CBOldTable,.run3-CBOldTable
        dc.w .duck-CBOldTable,.ball-CBOldTable,.ball-CBOldTable,.fast-CBOldTable
        dc.w .jump-CBOldTable,.stop-CBOldTable,.head-CBOldTable,.die-CBOldTable
.still: dc.b 1,-1
.slow:  dc.b 8,9,10,11,6,7,-1
.walk0: dc.b 8,9,10,11,6,7,-1
.run0:  dc.b 30,31,32,33,-1
.walk1: dc.b 14,15,16,17,12,13,-1
.run1:  dc.b 34,35,36,37,-1
.walk2: dc.b 20,21,22,23,18,19,-1
.run2:  dc.b 38,39,40,41,-1
.walk3: dc.b 26,27,28,29,24,25,-1
.run3:  dc.b 42,43,44,45,-1
.duck:  dc.b 57,-1
.ball:  dc.b 46,47,48,49,50,-1
.fast:  dc.b 46,47,50,48,49,50,-1
.jump:  dc.b 8,10,10,10,10,-1
.stop:  dc.b 55,56,55,56,55,56,55,56,-1
.head:  dc.b 5,-1
.die:   dc.b 77,78,79,80,81,82,-1
        even
    endif
