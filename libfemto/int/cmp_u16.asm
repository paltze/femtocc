; --- u16 cmp start --- ;

; Arguments
; R0 = a lo
; R1 = a hi
; R2 = b lo
; R3 = b hi

; Return
; R0 = 0x00 if a == b
;      0x01 if a > b
;      0xFF if a < b

; Clobbers: R0

__femto_cmp_u16:
    JLT __femto_cmp_u16_lt, R1, R3
    JGT __femto_cmp_u16_gt, R1, R3

    JLT __femto_cmp_u16_lt, R0, R2
    JGT __femto_cmp_u16_gt, R0, R2

    CLR R0
    RET

__femto_cmp_u16_lt:
    MOVI R0, 0xFF
    RET

__femto_cmp_u16_gt:
    MOVI R0, 1
    RET

; ---  u16 cmp end  --- ;
