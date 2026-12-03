; --- u16 mul start --- ;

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

__femto_mul_u16:
    PUSH R6
    PUSH R7
    PUSH R8
    PUSH R9
    PUSH R10

    CLR R4                  ; Product byte 2
    CLR R5                  ; Product byte 3
    MOVI R6, 16             ; 16 iterations
    MOVI R8, 1              ; CONST 1 (shift / mask / dec)
    MOVI R10, 7             ; CONST 7 (move LSB to MSB)

__femto_mul_u16_loop:
    CLR R7                  ; Carry out of 16-bit add = 0

    ; Test LSB of multiplier (R0 & 1)
    AND R9, R0, R8
    JZ __femto_mul_u16_shift, R9

    ; Add multiplicand (R3:R2) into upper accumulator (R5:R4)
    ADD R4, R4, R2
    SHR R9, SR, R8          ; R9 = low carry

    ADD R5, R5, R3
    SHR R7, SR, R8          ; R7 = high carry (part 1)

    ADD R5, R5, R9
    SHR R9, SR, R8          ; R9 = high carry (part 2)

    OR R7, R7, R9           ; R7 = total carry out (0 or 1)

__femto_mul_u16_shift:
    ; Shift 33-bit (R7 : R5 : R4 : R1 : R0) right by 1 bit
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
    JNZ __femto_mul_u16_loop, R6

    ; Move upper product bytes into return registers
    MOV R2, R4
    MOV R3, R5

    POP R10
    POP R9
    POP R8
    POP R7
    POP R6
    RET

; ---  u16 mul end  --- ;
