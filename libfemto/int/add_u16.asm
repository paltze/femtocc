; --- u16 add start --- ;

; Arguments
; R0 = a lo
; R1 = a hi
; R2 = b lo
; R3 = b hi

; Return
; R0 = sum lo
; R1 = sum hi
; R2 = carry out (0 or 1)

; Clobbers: R0, R1, R2, R4, R5

__femto_add_u16:
    MOVI R4, 1              ; Shift amount to extract SR carry bit (0x2)

    ; Add low bytes and capture carry immediately
    ADD R0, R0, R2
    SHR R5, SR, R4          ; R5 = carry from low byte (0 or 1)

    ; Add high bytes and capture carry immediately
    ADD R1, R1, R3
    SHR R2, SR, R4          ; R2 = carry from (a_hi + b_hi)

    ; Propagate low carry into high byte
    ADD R1, R1, R5
    SHR R5, SR, R4          ; R5 = carry from (sum_hi + low_carry)

    OR R2, R2, R5           ; Combined carry out
    RET

; ---  u16 add end  --- ;
