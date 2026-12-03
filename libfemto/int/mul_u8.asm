; --- u8 mul start --- ;

; Arguments
; R0 = multiplier
; R1 = multiplicand

; Return
; R0 = lower byte of product
; R1 = higher byte of product

; Clobbers: R0, R1, R2, R3, R4, R5

__femto_mul_u8:
    ; Set up variables
    MOVI R2, 1   ; CONST, for shifting, masking LSB
    MOVI R3, 1   ; Powers of two, also loop counting
    CLR R4       ; Accumulator lo
    CLR R5       ; Accumulator hi

__femto_mul_u8_loop:
    ; Test if current bit of multiplier (R0 & R3) is set
    AND R2, R0, R3
    JZ __femto_mul_u8_shift_c0, R2

    ; Multiplier bit is 1: add multiplicand to upper byte and capture carry
    MOVI R2, 1
    ADD R5, R5, R1
    SHR R2, SR, R2                  ; R2 = carry bit (SR bit 0x2 shifted to bit 0)
    JNZ __femto_mul_u8_shift_c1, R2

__femto_mul_u8_shift_c0:
    ; Shift 17-bit (0 : R5 : R4) right by 1 bit
    MOVI R2, 1
    SHR R4, R4, R2                  ; R4 >>= 1 (MSB becomes 0)
    AND R2, R5, R2                  ; R2 = LSB of R5
    JZ __femto_mul_u8_c0_r5, R2
    MOVI R2, 0x80
    OR R4, R4, R2                   ; Move LSB of R5 into MSB of R4

__femto_mul_u8_c0_r5:
    MOVI R2, 1
    SHR R5, R5, R2                  ; R5 >>= 1 (MSB becomes 0)
    JMP __femto_mul_u8_next

__femto_mul_u8_shift_c1:
    ; Shift 17-bit (1 : R5 : R4) right by 1 bit
    MOVI R2, 1
    SHR R4, R4, R2                  ; R4 >>= 1 (MSB becomes 0)
    AND R2, R5, R2                  ; R2 = LSB of R5
    JZ __femto_mul_u8_c1_r5, R2
    MOVI R2, 0x80
    OR R4, R4, R2                   ; Move LSB of R5 into MSB of R4
    
__femto_mul_u8_c1_r5:
    MOVI R2, 1
    SHR R5, R5, R2                  ; R5 >>= 1 (MSB becomes 0)
    MOVI R2, 0x80
    OR R5, R5, R2                   ; Set MSB of R5 to carry (1)
    MOVI R2, 1                      ; Restore R2 = 1 for loop shift

__femto_mul_u8_next:
    SHL R3, R3, R2
    JNZ __femto_mul_u8_loop, R3

    ; Exit sequence
    MOV R0, R4
    MOV R1, R5
    RET

; ---  u8 mul end  --- ;
