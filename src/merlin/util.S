
         XC    OFF
         XC
         REL
         DSK   UTIL.L

* Utility functions useful for export

         PUT   equiv
         USE   macros

* auxiliary stack info.  The stack data is kept in auxiliary memory page 1.
stkptr   HEX   00         ; pointer to current stack data
stkmask  DFB   %11111111  ; control how much of page is used

* push X onto auxiliary stack.
* * inputs
*   - X - value to push
*   - stkmask - mask the stack pointer (controls size of stack)
* * outputs
*   - Y - copy of new stack pointer
* * dirties - A
psh      ENT
         LDA   stkptr
         INC
         AND   stkmask
         TAY
         TXA
         STA   ALTZP
         STA   $0100,Y
         STA   MAINZP
         STY   stkptr
         RTS

* pull from auxiliary stack into X.    
* * inputs
*   - stkmask - mask the stack pointer (controls size of stack)
* * outputs
*   - X - value that was pulled
*   - A - copy of new stack pointer
* * dirties - Y
pul      ENT
         LDY   stkptr
         STA   ALTZP
         LDA   $0100,Y
         STA   MAINZP
         TAX
         DEY
         TYA
         AND   stkmask
         STA   stkptr
         RTS

* absolute value of accumulator
* * inputs - A
* * outputs - A
* * dirties - none
abs8     ENT
         ASL
         BCC   :pos
         ROR
         EOR   #$FF
         INC
         RTS
:pos     ROR
         RTS

* Multiply two bytes to get a word
* * inputs
*   - fac1 - first factor
*   - fac2 - second factor
* * outputs
*   - prod - 16 bit result
* * dirties - A,X,fac1
mulbb    ENT
         STZ   prod
         STZ   prod+1
         LDX   #$08
:loop    LSR   fac1
         BCC   :clr1
         CLC
         LDA   prod+1
         ADC   fac2
         STA   prod+1
:clr1    ROR   prod+1
         ROR   prod
         DEX
         BNE   :loop
         RTS

* get remainder of prod/fac for u16
* mod_u16  ENT
*          LDA   #$00       ; lo-remainder
*          LDY   #$00       ; hi-remainder
*          LDX   #$10       ; bits
* :loop    ASL   prod
*          ROL   prod+1
*          ROL
*          PHA
*          TYA
*          ROL
*          TAY
*          PLA

*          PHX
*          TAX
*          SEC
*          SBC   fac1
*          PHA
*          TYA
*          SBC   fac2
*          PHA
*          BCS   :reset
*          PLA
*          PLA
*          TXA
*          BRA   :cont
* :reset   PLY
*          PLA
* :cont    PLX

*          DEX
*          BNE   :loop
*          STA   prod
*          STY   prod+1
*          RTS
         
* Get remainder allowing for signed numerator by a simple method.
* This is fast if quotient is small, slow if quotient is large.
* * inputs
*   - fac1 - denominator low
*   - fac2 - denominator high
*   - prod - numerator
* * outputs
*   - prod - remainder
* * dirties - A
mod      ENT
         LDA   prod+1
         BMI   :neg
:loop    SEC
         LDA   prod
         SBC   fac1
         STA   prod
         LDA   prod+1
         SBC   fac2
         STA   prod+1
         BCS   :loop
:add     CLC
         LDA   prod
         ADC   fac1
         STA   prod
         LDA   prod+1
         ADC   fac2
         STA   prod+1
         RTS
:neg     JSR   :add
         BMI   :neg
         RTS

         DO    _game

* copy memory iterating backwards, useful for in-place expansion
* * inputs
*   - X - count of bytes to copy
*   - MVEND - end of read buffer (1 past last byte)
*   - MVDST - end of write buffer (1 past last byte)
* * outputs
*   - A - last value copied
*   - X - 0
*   - MVEND - start of read buffer
*   - MVDST - start of write buffer
cp_in_pl ENT
         dec16 MVEND
         dec16 MVDST
         LDA   (MVEND)
         STA   (MVDST)
         DEX
         BNE   cp_in_pl
         RTS

* Save aux pages C and D to HGR1 screen holes.
* inputs - none
* outputs - none
* dirties - A,X,MVSRC,MVEND,MVDST
cd2hol   ENT
         LDX   #64       ; count of holes
         mkptr $C00;MVSRC
         mkptr $C07;MVEND
         mkptr $2078;MVDST
:loop    CLC
         JSR   AUXMOVE
* AUXMOVE end state is as follows:
* MVEND unchanged, MVDST+=MVEND+1-MVSRC, MVSRC=MVEND+1
         addu8 #8;MVEND
         addu8 #$78;MVDST
         DEX
         BNE   :loop
         RTS

* Restore aux pages C and D from HGR1 screen holes.
* inputs - none
* outputs - none
* dirties - A,X,MVSRC,MVEND,MVDST
hol2cd   ENT
         LDX   #64       ; count of holes
         mkptr $2078;MVSRC
         mkptr $207F;MVEND
         mkptr $C00;MVDST
:loop    SEC
         JSR   AUXMOVE
* AUXMOVE end state is as follows:
* MVEND unchanged, MVDST+=MVEND+1-MVSRC, MVSRC=MVEND+1
         addu8 #$78;MVSRC
         addu8 #$80;MVEND
         DEX
         BNE   :loop
         RTS

         FIN
