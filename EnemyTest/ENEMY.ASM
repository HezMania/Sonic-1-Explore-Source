; ENEMY.ASM - reconstruction of the two exported objects, dated 1990-10-19.
; Evidence: local CodeBook 32, ENEMY.ASM 6-132,183-331,573-598.
; No original assembly, enemy graphics or complete piece records were supplied.
; Include in the 68000 region before EndOfRom. See build_enemy.py for hooks.
; Long calls keep this module independent of the distance to the engine.
;
; Original sproffset words $03D0 and $2580 refer to different graphics in
; REV01. The test PLC has 24 tiles at $3E8. Keep the original palette bits.
Enemy00Original equ $03D0
Enemy01Original equ $2580
EnemyXBase      equ $3E8
emymaxspd       equ $400

enemy00:
        tst.b   r_no0(a0)
        bne.s   .active
        move.b  #2,r_no0(a0)
        move.b  #14,sprvs(a0)
        move.b  #7,sprhs(a0)
        move.l  #enemypat,patbase(a0)
        move.w  #EnemyXBase,sproffset(a0)
        move.b  #4,actflg(a0)
        move.b  #20,sprhsize(a0)
        move.b  #2,sprpri(a0)
        move.b  #1,colicnt(a0)
        clr.b   colino(a0)               ; no documented damaging collision
        move.b  #48*2-1,pattimm(a0)
        move.b  #4,r_no1(a0)            ; starts falling
        move.b  #2,mstno(a0)
        move.b  #$FF,obPrevAni(a0)
        clr.l   xspeed(a0)
        clr.w   mspeed(a0)
        clr.b   fcolflag(a0)
        bsr.w   enemy_dirchk
.active:
        moveq   #0,d0
        move.b  r_no1(a0),d0
        move.w  .states(pc,d0.w),d1
        jsr     .states(pc,d1.w)
        lea     enemychg(pc),a1
        bsr.w   enemy_patchg
        ; Discard an object that fell through the level before coordinates wrap.
        move.w  (scralim_down).w,d0
        addi.w  #$140,d0
        cmp.w   yposi(a0),d0
        blo.s   .lost
        jmp     (frameoutchk).l
.lost:
        jmp     (frameout).l
.states:
        dc.w    emy00_0-.states,emy00_1-.states,emy00_2-.states,emy00_3-.states

; Ground. Timer 95 through 0 gives 96 grounded updates after landing.
emy00_0:
        clr.l   xspeed(a0)
        bsr.w   enemy_floor
        btst    #cd_jump,cddat(a0)
        bne.s   enemy_fall
        bsr.w   enemy_dirchk
        subq.b  #1,pattimm(a0)
        bpl.s   .wait
        move.w  #-$200,xspeed(a0)
        btst    #0,cddat(a0)
        beq.s   .launch
        neg.w   xspeed(a0)
.launch:
        move.w  #-$600,yspeed(a0)
        move.b  #2,r_no1(a0)
        move.b  #1,mstno(a0)
        bset    #cd_jump,cddat(a0)
.wait:
        rts

; Rise. Keep horizontal speed fixed for the whole hop.
emy00_1:
        jsr     (speedset).l
        tst.w   yspeed(a0)
        bmi.s   enemy_still_up
enemy_fall:
        move.b  #4,r_no1(a0)
        move.b  #2,mstno(a0)
        bset    #cd_jump,cddat(a0)
enemy_still_up:
        rts

; Fall. Use the actual two-sensor player floor routine (FCOL.ASM).
emy00_2:
        jsr     (speedset).l
        bsr.s   enemy_floor
        btst    #cd_jump,cddat(a0)
        bne.s   .air
        clr.l   xspeed(a0)
        clr.w   yposi+2(a0)
        clr.b   r_no1(a0)
        clr.b   mstno(a0)
        move.b  #48*2-1,pattimm(a0)
.air:
        rts
emy00_3:                                ; documented as unreachable
        rts

; Adapter for REV01. fcol sets the air bit on losing contact, but expects
; the caller to clear it on approach. A distance outside +/-14 is not a hit.
; Its restart-animation write and player scratch angles must not leak out.
enemy_floor:
        move.l  (dirstk).w,-(sp)
        move.w  mstno(a0),-(sp)
        bclr    #cd_jump,cddat(a0)
        clr.b   direc(a0)               ; floor probes only, no wall running
        jsr     (fcol).l
        move.w  (sp)+,mstno(a0)
        move.l  (sp)+,(dirstk).w
        cmpi.w  #-14,d1
        blt.s   .miss
        cmpi.w  #14,d1
        ble.s   .done
.miss:
        bset    #cd_jump,cddat(a0)
.done:
        rts

; Only the test harness assigns frame selection to the subtype. Never animate.
enemy01:
        tst.b   r_no0(a0)
        bne.s   .display
        move.b  #2,r_no0(a0)
        move.l  #enemypat2,patbase(a0)
        move.w  #($2000+EnemyXBase),sproffset(a0)
        move.b  #4,actflg(a0)
        move.b  #24,sprhsize(a0)
        move.b  #2,sprpri(a0)
        clr.b   colino(a0)
        move.b  userflag(a0),d0
        cmpi.b  #2,d0
        bls.s   .valid
        moveq   #0,d0
.valid:
        move.b  d0,patno(a0)
.display:
        jmp     (frameoutchk).l

; Unlike the player's facing convention, bit 0 means player is on the right.
enemy_dirchk:
        andi.b  #$FC,cddat(a0)
        move.w  (playerwk+xposi).w,d0
        cmp.w   xposi(a0),d0
        bls.s   .left
        bset    #0,cddat(a0)
.left:
        rts

; Unused ENEMY.ASM 192-203 helper. Avoid collision with PLAYER's levermove.
enemy_levermove:
        move.w  #emymaxspd,mspeed(a0)
        move.b  direc(a0),d0
        jsr     (sinset).l
        muls.w  mspeed(a0),d1
        asr.l   #8,d1
        move.w  d1,xspeed(a0)
        muls.w  mspeed(a0),d0
        asr.l   #8,d0
        move.w  d0,yspeed(a0)
        rts

; Early patchg behavior per chapter 32, with the shipped object's RAM fields.
; Resolve the script before the timer check. Only horizontal status participates.
enemy_patchg:
        moveq   #0,d0
        move.b  mstno(a0),d0
        cmp.b   obPrevAni(a0),d0
        beq.s   .lookup
        move.b  d0,obPrevAni(a0)
        clr.b   patcnt(a0)
        clr.b   pattim(a0)
.lookup:
        add.w   d0,d0
        adda.w  (a1,d0.w),a1
        subq.b  #1,pattim(a0)
        bpl.s   .done
        move.b  (a1),pattim(a0)
        moveq   #0,d1
        move.b  patcnt(a0),d1
        move.b  1(a1,d1.w),d0
        bmi.s   .cmd
.next:
        move.b  d0,d1
        andi.b  #$1F,d0
        move.b  d0,patno(a0)
        move.b  cddat(a0),d0
        andi.b  #1,d0
        lsr.b   #5,d1
        eor.b   d0,d1
        andi.b  #$FC,actflg(a0)
        or.b    d1,actflg(a0)
        addq.b  #1,patcnt(a0)
.done:
        rts
.cmd:
        cmpi.b  #$FF,d0
        bne.s   .back
        clr.b   patcnt(a0)
        move.b  1(a1),d0
        bra.s   .next
.back:
        cmpi.b  #$FE,d0
        bne.s   .change
        move.b  2(a1,d1.w),d0
        sub.b   d0,patcnt(a0)
        sub.b   d0,d1
        move.b  1(a1,d1.w),d0
        bra.s   .next
.change:
        cmpi.b  #$FD,d0
        bne.s   .advance
        move.b  2(a1,d1.w),mstno(a0)
        rts
.advance:
        cmpi.b  #$FC,d0
        bne.s   .done
        addq.b  #2,r_no0(a0)
        rts

enemychg:
        dc.w    .idle-enemychg,.rise-enemychg,.fall-enemychg
.idle:  dc.b    7,0,1,1,0,2,2,-1
.rise:  dc.b    7,3,-1
.fall:  dc.b    7,4,-1
        even

; All following cuts and offsets are diagnostic. A 2x2 group contains four
; copies of placeholderX. Tile IDs and reuse here describe only this test.
; Set the lower edge at +14 so the X rectangle touches the sensed floor.
EnemyBox macro base
        spritePiece -20,-26,2,2,base,0,0,0,0
        spritePiece  -4,-26,2,2,base,0,0,0,0
        spritePiece  12,-26,1,2,base,0,0,0,0
        spritePiece -20,-10,2,2,base,0,0,0,0
        spritePiece  -4,-10,2,2,base,0,0,0,0
        spritePiece  12,-10,1,2,base,0,0,0,0
        spritePiece -20,  6,2,1,base,0,0,0,0
        spritePiece  -4,  6,2,1,base,0,0,0,0
        spritePiece  12,  6,1,1,base,0,0,0,0
        endm

enemypat: mappingsTable
        mappingsTableEntry.w .E01
        mappingsTableEntry.w .E02
        mappingsTableEntry.w .E03
        mappingsTableEntry.w .E04
        mappingsTableEntry.w .E05
.E01:   spriteHeader
        EnemyBox 0
.E01_End
.E02:   spriteHeader
        EnemyBox 4
.E02_End
.E03:   spriteHeader
        EnemyBox 8
.E03_End
.E04:   spriteHeader
        EnemyBox 12
.E04_End
.E05:   spriteHeader
        EnemyBox 16
.E05_End
        even

EnemyRow macro row
        spritePiece -24,row,2,2,20,0,0,0,0
        spritePiece  -8,row,2,2,20,0,0,0,0
        spritePiece   8,row,2,2,20,0,0,0,0
        endm

enemypat2: mappingsTable
        mappingsTableEntry.w .E1
        mappingsTableEntry.w .E2
        mappingsTableEntry.w .E3
.E1:    spriteHeader
        EnemyRow -24
        EnemyRow -8
        EnemyRow 8
.E1_End
.E2:    spriteHeader
        EnemyRow -16
        EnemyRow 0
.E2_End
.E3:    spriteHeader
        spritePiece -4,-4,1,1,20,0,0,0,0
.E3_End
        even

EnemyXcg:
        binclude "EnemyX.nem"
        even
EnemyXend:
