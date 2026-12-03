; --- i16 neg start --- ;

; Arguments
; R0 = value lo
; R1 = value hi

; Return
; R0 = -value lo
; R1 = -value hi

; Clobbers: R0, R1, R2, R3

__femto_neg_i16:
    NOT R0, R0
    NOT R1, R1
    MOVI R2, 1
    ADD R0, R0, R2
    SHR R3, SR, R2          ; R3 = carry from low byte (0 or 1)
    ADD R1, R1, R3
    RET

; ---  i16 neg end  --- ;
