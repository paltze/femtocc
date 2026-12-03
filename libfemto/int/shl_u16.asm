; --- u16 shl start --- ;

; Arguments
; R0 = value lo
; R1 = value hi
; R2 = shift amount (u8)

; Return
; R0 = result lo
; R1 = result hi

; Clobbers: R0, R1, R2, R3, R4

__femto_shl_u16:
    JZ __femto_shl_u16_done, R2     ; Shift by 0: no-op

    MOVI R3, 16
    JLT __femto_shl_u16_lt16, R2, R3
    CLR R0                          ; Shift >= 16: result is 0
    CLR R1
    RET

__femto_shl_u16_lt16:
    MOVI R3, 8
    JLT __femto_shl_u16_lt8, R2, R3

    ; 8 <= shift <= 15
    SUB R2, R2, R3                  ; R2 = shift - 8 (0..7)
    SHL R1, R0, R2
    CLR R0
    RET

__femto_shl_u16_lt8:
    ; 1 <= shift <= 7
    SUB R4, R3, R2                  ; R4 = 8 - shift (1..7)
    SHR R4, R0, R4                  ; Bits crossing from lo into hi
    SHL R1, R1, R2
    OR R1, R1, R4
    SHL R0, R0, R2

__femto_shl_u16_done:
    RET

; ---  u16 shl end  --- ;
