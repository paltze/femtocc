; --- u8 div and mod start --- ;

; Arguments
; R0 = dividend
; R1 = divisor

; Return
; R0 = remainder
; R1 = quotient

; Clobbers: R0, R1, R2, R3, R4

__femto_divmod_u8:
    CLR R2                  ; Remainder = 0
    MOVI R4, 8              ; 8 bits to process

__femto_divmod_u8_loop:
    ; 1. Extract MSB of R0 into R3 (R3 = R0 >> 7)
    MOVI R3, 7
    SHR R3, R0, R3

    ; 2. Shift [R2 | R0] left by 1 bit
    ADD R2, R2, R2          ; R2 <<= 1
    ADD R2, R2, R3          ; R2 |= MSB(R0)
    ADD R0, R0, R0          ; R0 <<= 1 (bit 0 is now 0)

    ; 3. Trial subtraction: R2 = R2 - R1
    SUB R2, R2, R1

    ; Check if borrow/underflow occurred
    MOVI R3, 1
    SHR R3, SR, R3
    JNZ __femto_divmod_u8_restore, R3

    ; Divisor fit: set quotient bit to 1
    INC R0
    JMP __femto_divmod_u8_next

__femto_divmod_u8_restore:
    ; Divisor didn't fit: restore R2 (quotient bit stays 0)
    ADD R2, R2, R1

__femto_divmod_u8_next:
    MOVI R3, 1
    SUB R4, R4, R3
    JNZ __femto_divmod_u8_loop, R4

    ; Move results into expected return registers
    MOV R1, R0              ; R1 = quotient
    MOV R0, R2              ; R0 = remainder
    RET

; ---  u8 div and mod end  --- ;
