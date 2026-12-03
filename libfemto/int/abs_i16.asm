; --- i16 abs start --- ;

; Arguments
; R0 = value lo
; R1 = value hi

; Return
; R0 = |value| lo
; R1 = |value| hi

; Clobbers: R0, R1, R2, R3

__femto_abs_i16:
    MOVI R2, 0x80
    AND R2, R1, R2
    JZ __femto_abs_i16_done, R2

    ; Negative: compute ~x + 1
    NOT R0, R0
    NOT R1, R1
    MOVI R2, 1
    ADD R0, R0, R2
    SHR R3, SR, R2          ; R3 = carry from low byte
    ADD R1, R1, R3

__femto_abs_i16_done:
    RET

; ---  i16 abs end  --- ;
