;
; Name: Abdullah Bin Sharif
; Course: ECE 4375, Texas Tech University
;
; Final Project test program
; Uses every instruction and addressing mode from instListV3.asm.
; Many instructions use a register written by the instruction right before
; them, so the hazard detector has to stall for them to get the right value.

start:
	ld	r1, #$ABCDEF12		; LD immediate		r1  = ABCDEF12
	ld	r2, #5			; LD immediate		r2  = 5
	ld	r3, #3			; LD immediate		r3  = 3
	add	r4, r2, r3		; ADD register		r4  = 8 (hazard on r3)
	add	r5, r4, #1		; ADD immediate		r5  = 9 (hazard on r4)
	sub	r6, r5, r2		; SUB register		r6  = 4
	sub	r7, r6, #1		; SUB immediate		r7  = 3
	not	r8, r7			; NOT			r8  = FFFFFFFC
	xor	r9, r1, #$FFFF0000	; XOR immediate		r9  = 5432EF12
	xor	r10, r9, r1		; XOR register		r10 = FFFF0000
	and	r11, r1, #$0000FFFF	; AND immediate		r11 = 0000EF12
	and	r12, r1, r10		; AND register		r12 = ABCD0000
	or	r13, r11, #$00F00000	; OR immediate		r13 = 00F0EF12
	or	r14, r13, r12		; OR register		r14 = ABFDEF12
	sl	r15, r2, #4		; SL immediate		r15 = 00000050
	sl	r16, r2, r3		; SL register		r16 = 00000028
	sr	r17, r1, #8		; SR immediate		r17 = 00ABCDEF
	sr	r18, r1, r2		; SR register		r18 = 055E6F78
	st	r14, $10		; ST direct		RAM[16] = ABFDEF12
	st	r1, $200		; ST direct		RAM[0]  = ABCDEF12 ($200 uses the low 7 bits)
	ld	r19, $10		; LD direct		r19 = ABFDEF12
	ld	r20, $200		; LD direct		r20 = ABCDEF12
	add	r21, r20, #1		; load-use hazard	r21 = ABCDEF13
	ld	r22, #3			; loop counter		r22 = 3
	ld	r23, #0			; loop total		r23 = 0
loop:
	add	r23, r23, #2		; r23 += 2
	sub	r22, r22, #1		; r22 -= 1, sets Z when it reaches 0
	bnz	#loop			; taken twice, falls through on the third pass
	bz	#skip			; Z = 1 from the last SUB, taken
	ld	r24, #$BAD		; skipped, r24 stays 0
skip:
	ld	r25, #$600D		; r25 = 0000600D
	sub	r26, r25, #1		; r26 = 0000600C, Z = 0
	bz	#bad			; not taken
	bra	#done			; always taken
bad:
	ld	r27, #$BAD		; skipped, r27 stays 0
done:
	ld	r28, #$D0E		; r28 = 00000D0E
end:
	bra	#end			; stay here
