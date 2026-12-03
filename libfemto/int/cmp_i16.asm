; --- i16 cmp start --- ;

; Arguments
; R0 = a lo
; R1 = a hi
; R2 = b lo
; R3 = b hi

; Return
; R0 = 0x00 if a == b
;      0x01 if a > b
;      0xFF if a < b

; Clobbers: R0, R4, R5

__femto_cmp_i16:
    MOVI R4, 0x80
    XOR R5, R1, R4          ; R5 = a_hi ^ 0x80
    XOR R4, R3, R4          ; R4 = b_hi ^ 0x80

    JLT __femto_cmp_i16_lt, R5, R4
    JGT __femto_cmp_i16_gt, R5, R4

    JLT __femto_cmp_i16_lt, R0, R2
    JGT __femto_cmp_i16_gt, R0, R2

    CLR R0
    RET

__femto_cmp_i16_lt:
    MOVI R0, 0xFF
    RET

__femto_cmp_i16_gt:
    MOVI R0, 1
    RET

; ---  i16 cmp end  --- ;
