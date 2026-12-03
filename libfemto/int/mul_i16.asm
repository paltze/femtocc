; --- i16 mul start --- ;

; Arguments
; R0 = multiplier lo
; R1 = multiplier hi
; R2 = multiplicand lo
; R3 = multiplicand hi

; Return
; R0 = product byte 0 (lowest)
; R1 = product byte 1
; R2 = product byte 2
; R3 = product byte 3 (highest)

; Clobbers: R0, R1, R2, R3, R4, R5

; Uses stack

__femto_mul_i16:
    PUSH R6
    PUSH R7
    PUSH R8
    PUSH R9
    PUSH R10

    ; Precompute upper-16-bit signed correction: C = (s_a ? b : 0) + (s_b ? a : 0)
    CLR R4                  ; Correction lo
    CLR R5                  ; Correction hi
    MOVI R8, 1              ; CONST 1
    MOVI R7, 0x80           ; Sign bit mask

    AND R9, R1, R7
    JZ __femto_mul_i16_chk_b, R9
    MOV R4, R2
    MOV R5, R3

__femto_mul_i16_chk_b:
    AND R9, R3, R7
    JZ __femto_mul_i16_init, R9
    ADD R4, R4, R0
    SHR R9, SR, R8          ; R9 = low carry
    ADD R5, R5, R1
    ADD R5, R5, R9

__femto_mul_i16_init:
    PUSH R4                 ; Save correction lo
    PUSH R5                 ; Save correction hi

    ; Unsigned 16x16 -> 32-bit shift-and-add
    CLR R4                  ; Product byte 2
    CLR R5                  ; Product byte 3
    MOVI R6, 16             ; 16 iterations
    MOVI R10, 7             ; CONST 7 (move LSB to MSB)

__femto_mul_i16_loop:
    CLR R7                  ; Carry out = 0

    AND R9, R0, R8
    JZ __femto_mul_i16_shift, R9

    ADD R4, R4, R2
    SHR R9, SR, R8          ; Low carry

    ADD R5, R5, R3
    SHR R7, SR, R8          ; High carry (part 1)

    ADD R5, R5, R9
    SHR R9, SR, R8          ; High carry (part 2)

    OR R7, R7, R9           ; Total carry out (0 or 1)

__femto_mul_i16_shift:
    SHR R0, R0, R8
    SHL R9, R1, R10
    OR R0, R0, R9

    SHR R1, R1, R8
    SHL R9, R4, R10
    OR R1, R1, R9

    SHR R4, R4, R8
    SHL R9, R5, R10
    OR R4, R4, R9

    SHR R5, R5, R8
    SHL R9, R7, R10
    OR R5, R5, R9

    SUB R6, R6, R8
    JNZ __femto_mul_i16_loop, R6

    ; Apply signed correction to upper 16 bits: (R5:R4) -= C
    POP R9                  ; Correction hi
    POP R7                  ; Correction lo
    SUB R4, R4, R7
    SHR R7, SR, R8          ; Low borrow (R8 == 1)
    SUB R5, R5, R9
    SUB R5, R5, R7

    MOV R2, R4
    MOV R3, R5

    POP R10
    POP R9
    POP R8
    POP R7
    POP R6
    RET

; ---  i16 mul end  --- ;
