; --- u16 div and mod start --- ;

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

__femto_divmod_u16:
    PUSH R6
    PUSH R7
    PUSH R8
    PUSH R9
    PUSH R10

    CLR R4                  ; Remainder lo = 0
    CLR R5                  ; Remainder hi = 0
    MOVI R6, 16             ; 16 bits to process
    MOVI R8, 1              ; CONST 1
    MOVI R10, 7             ; CONST 7 (extract MSB)

__femto_divmod_u16_loop:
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

    SHL R0, R0, R8          ; LSB of quotient is now 0

    ; 2. Trial subtraction: (R5:R4) -= (R3:R2)
    SUB R4, R4, R2
    SHR R9, SR, R8          ; R9 = low borrow

    SUB R5, R5, R3
    SHR R7, SR, R8          ; R7 = high borrow (part 1)

    SUB R5, R5, R9
    SHR R9, SR, R8          ; R9 = high borrow (part 2)

    OR R7, R7, R9
    JNZ __femto_divmod_u16_restore, R7

    ; Divisor fit: set quotient LSB to 1
    OR R0, R0, R8
    JMP __femto_divmod_u16_next

__femto_divmod_u16_restore:
    ; Divisor didn't fit: restore (R5:R4) += (R3:R2)
    ADD R4, R4, R2
    SHR R9, SR, R8          ; R9 = low carry
    ADD R5, R5, R3
    ADD R5, R5, R9

__femto_divmod_u16_next:
    SUB R6, R6, R8
    JNZ __femto_divmod_u16_loop, R6

    ; Place results in return registers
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

; ---  u16 div and mod end  --- ;
