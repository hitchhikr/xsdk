; =======================================================
; Shrinkler data depacker by Blueberry
; Adapted to the X68000
; =======================================================
                        mc68000
                        opt     o+
                        opt     a+

; =======================================================
INIT_ONE_PROB           equ     $8000
ADJUST_SHIFT            equ     4
SINGLE_BIT_CONTEXTS     equ     1
NUM_CONTEXTS            equ     1536
PROB_LEN                equ     (8*1024)
DEST_LEN                equ     (128*1024)

; =======================================================
                        xdef    _start
_start:
                        lea     .packed_data(pc),a4             ; source
                        lea     $7ffe(a1),a2                    ; probs
                        pea     (a1)                            ; dest
.init:
                        move.w  #INIT_ONE_PROB,-(a2)
                        addq.w  #8,d5
                        bpl.b   .init
                        swap    d5
                        moveq   #1,d3
                        moveq   #0,d0
.lit:
                        addq.b  #1,d0
.getlit:
                        bsr.b   .getbit
                        addx.b  d0,d0
                        bcc.b   .getlit
                        move.b  d0,(a1)+
                        bsr.b   .getkind
                        bcc.b   .lit
                        moveq   #-1,d0
                        bsr.b   .getbit
                        bcc.b   .readoffset
.readlength:
                        moveq   #4,d0
                        bsr.b   .getnumber
.copyloop:
                        move.b  (a1,d1.l),(a1)+
                        subq.l  #1,d7
                        bne.b   .copyloop
                        bsr.b   .getkind
                        bcc.b   .lit
.readoffset:
                        moveq   #3,d0
                        bsr.b   .getnumber
                        moveq   #2,d1
                        sub.l   d7,d1
                        bne.b   .readlength
                        rts
.getkind:
                        move.l  a1,d4
                        moveq   #1,d0
                        and.l   d4,d0
                        lsl.w   #8,d0
                        bra.b   .getbit
.getnumber:
                        lsl.w   #8,d0
.numberloop:
                        addq.b  #2,d0
                        bsr.b   .getbit
                        bcs.b   .numberloop
                        moveq   #1,d7
                        subq.b  #1,d0
.bitsloop:
                        bsr.b   .getbit
                        addx.l  d7,d7
                        subq.b  #2,d0
                        bcc.b   .bitsloop
                        rts
.readbit:
                        add.l   d5,d5
                        bne.b   .nonewword
                        move.l  (a4)+,d5
                        addx.l  d5,d5
.nonewword:
                        addx.w  d2,d2
                        add.w   d3,d3
.getbit:
                        tst.w   d3
                        bpl.b   .readbit
                        lea     2(a2,d0.l),a5
                        add.l   d0,a5
                        move.w  (a5),d4
                        lsr.w   #ADJUST_SHIFT,d4
                        sub.w   d4,(a5)
                        add.w   (a5),d4
                        mulu    d3,d4
                        swap    d4
                        sub.w   d4,d2
                        blo.b   .one
                        sub.w   d4,d3
                        rts
.one:
                        add.w   #$FFFF>>ADJUST_SHIFT,(a5)
                        move.w  d4,d3
                        add.w   d4,d2
                        rts

; =======================================================
.packed_data:
                        incbin  "PACKED"
                        even
