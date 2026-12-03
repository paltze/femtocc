; --- i16 div and mod start --- ;

; Arguments
; R0 = dividend lo
; R1 = dividend hi
; R2 = divisor lo
; R3 = divisor hi

; Return
; R0 = remainder lo
; R1 = remainder hi
; R2 = quotient lo
; R3 = quotient hi

; Clobbers: R0, R1, R2, R3, R4, R5

; Uses stack

__femto_divmod_i16:
    PUSH R6
    PUSH R7
    PUSH R8
    PUSH R9
    PUSH R10

    MOVI R8, 1              ; CONST 1
    MOVI R7, 0x80           ; Sign bit mask

    ; Record result signs
    AND R4, R1, R7          ; R4 = sign of remainder (sign of dividend)
    XOR R5, R1, R3
    AND R5, R5, R7          ; R5 = sign of quotient (sign(a) ^ sign(b))
    PUSH R4                 ; Save sign_r
    PUSH R5                 ; Save sign_q

    ; |dividend| in R1:R0
    JZ __femto_divmod_i16_abs_b, R4
    NOT R0, R0
    NOT R1, R1
    ADD R0, R0, R8
    SHR R9, SR, R8
    ADD R1, R1, R9

__femto_divmod_i16_abs_b:
    ; |divisor| in R3:R2
    AND R9, R3, R7
    JZ __femto_divmod_i16_init, R9
    NOT R2, R2
    NOT R3, R3
    ADD R2, R2, R8
    SHR R9, SR, R8
    ADD R3, R3, R9

__femto_divmod_i16_init:
    CLR R4                  ; Remainder lo = 0
    CLR R5                  ; Remainder hi = 0
    MOVI R6, 16             ; 16 bits to process
    MOVI R10, 7             ; CONST 7 (extract MSB)

__femto_divmod_i16_loop:
    ; 1. Shift 32-bit [R5 : R4 : R1 : R0] left by 1 bit
    SHL R5, R5, R8
    SHR R9, R4, R10
    OR R5, R5, R9

    SHL R4, R4, R8
    SHR R9, R1, R10
    OR R4, R4, R9

    SHL R1, R1, R8
    SHR R9, R0, R10
    OR R1, R1, R9

    SHL R0, R0, R8

    ; 2. Trial subtraction: (R5:R4) -= (R3:R2)
    SUB R4, R4, R2
    SHR R9, SR, R8          ; Low borrow

    SUB R5, R5, R3
    SHR R7, SR, R8          ; High borrow (part 1)

    SUB R5, R5, R9
    SHR R9, SR, R8          ; High borrow (part 2)

    OR R7, R7, R9
    JNZ __femto_divmod_i16_restore, R7

    ; Divisor fit: set quotient LSB to 1
    OR R0, R0, R8
    JMP __femto_divmod_i16_next

__femto_divmod_i16_restore:
    ; Divisor didn't fit: restore (R5:R4) += (R3:R2)
    ADD R4, R4, R2
    SHR R9, SR, R8          ; Low carry
    ADD R5, R5, R3
    ADD R5, R5, R9

__femto_divmod_i16_next:
    SUB R6, R6, R8
    JNZ __femto_divmod_i16_loop, R6

    ; Apply sign to quotient (currently in R1:R0)
    POP R7                  ; sign_q
    JZ __femto_divmod_i16_sign_r, R7
    NOT R0, R0
    NOT R1, R1
    ADD R0, R0, R8
    SHR R9, SR, R8
    ADD R1, R1, R9

__femto_divmod_i16_sign_r:
    ; Apply sign to remainder (currently in R5:R4)
    POP R7                  ; sign_r
    JZ __femto_divmod_i16_done, R7
    NOT R4, R4
    NOT R5, R5
    ADD R4, R4, R8
    SHR R9, SR, R8
    ADD R5, R5, R9

__femto_divmod_i16_done:
    MOV R2, R0              ; Quotient lo
    MOV R3, R1              ; Quotient hi
    MOV R0, R4              ; Remainder lo
    MOV R1, R5              ; Remainder hi

    POP R10
    POP R9
    POP R8
    POP R7
    POP R6
    RET

; ---  i16 div and mod end  --- ;
