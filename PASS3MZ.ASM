; Cut YUKA frames. Only the bounds and piece counts survived for the
; platforms. Limit each sprite to 12 consecutive X tiles, including the
; broad platform which therefore needs 12 pieces instead of the original 10.
MarbleXcg:
        binclude "MarbleX.nem"
        even
CBMarble:
        tst.b   r_no0(a0)
        bne.s   .step
        move.b  #2,r_no0(a0)
        move.l  #CBMarbleMap,patbase(a0)
        move.w  #$4371,sproffset(a0)
        move.b  #$14,actflg(a0)
        move.b  #4,sprpri(a0)
        move.b  #16,sprhsize(a0)
        move.b  #24,sprvs(a0)
        move.b  userflag(a0),patno(a0)
        beq.s   .step
        cmpi.b  #1,userflag(a0)
        bne.s   .fire
        move.b  #64,sprhsize(a0)
        move.b  #32,sprvs(a0)
.step:
        cmpi.b  #2,userflag(a0)
        bhs.s   .fire
; Use solid sides as well as a rideable top. No slope table survives.
        moveq   #0,d1
        move.b  sprhsize(a0),d1
        addi.w  #$B,d1
        moveq   #0,d2
        move.b  sprvs(a0),d2
        move.w  d2,d3
        addq.w  #1,d3
        move.w  xposi(a0),d4
        jsr     (atariridesub).l
        jmp     (frameoutchk).l
.fire:
        move.b  #8,sprhsize(a0)
        move.b  #16,sprvs(a0)
        move.b  #$84,colino(a0)
        move.b  (gametimer+1).w,d0
        lsr.b   #3,d0
        andi.b  #3,d0
        addq.b  #2,d0
        move.b  d0,patno(a0)
        jmp     (frameoutchk).l
CBMarbleMap: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
        mappingsTableEntry.w .f2
        mappingsTableEntry.w .f3
        mappingsTableEntry.w .f4
        mappingsTableEntry.w .f5
.f0:    spriteHeader
        spritePiece -16,-24,2,2,0,0,0,0,0
        spritePiece 0,-24,2,2,0,1,0,0,0
        spritePiece -16,-8,2,2,0,0,0,0,0
        spritePiece 0,-8,2,2,0,1,0,0,0
        spritePiece -16,8,2,2,0,0,0,0,0
        spritePiece 0,8,2,2,0,1,0,0,0
.f0_End
.f1:    spriteHeader
        spritePiece -64,-32,4,3,0,0,0,0,0
        spritePiece -32,-32,4,3,0,0,0,0,0
        spritePiece 0,-32,4,3,0,0,0,0,0
        spritePiece 32,-32,4,3,0,0,0,0,0
        spritePiece -64,-8,4,3,0,0,0,0,0
        spritePiece -32,-8,4,3,0,0,0,0,0
        spritePiece 0,-8,4,3,0,0,0,0,0
        spritePiece 32,-8,4,3,0,0,0,0,0
        spritePiece -64,16,4,2,0,0,0,0,0
        spritePiece -32,16,4,2,0,0,0,0,0
        spritePiece 0,16,4,2,0,0,0,0,0
        spritePiece 32,16,4,2,0,0,0,0,0
.f1_End
.f2:    spriteHeader
        spritePiece -8,-16,2,2,0,0,0,0,0
        spritePiece -8,0,2,2,4,0,0,0,0
.f2_End
.f3:    spriteHeader
        spritePiece -8,-16,2,2,4,0,0,0,0
        spritePiece -8,0,2,2,8,0,0,0,0
.f3_End
.f4:    spriteHeader
        spritePiece -8,-16,2,2,8,0,0,0,0
        spritePiece -8,0,2,2,0,0,0,0,0
.f4_End
.f5:    spriteHeader
        spritePiece -8,-16,2,2,0,0,0,0,0
        spritePiece -8,0,2,2,4,1,1,0,0
.f5_End
        even
