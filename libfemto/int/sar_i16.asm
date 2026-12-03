; --- i16 sar start --- ;

; Arguments
; R0 = value lo
; R1 = value hi
; R2 = shift amount (u8)

; Return
; R0 = result lo
; R1 = result hi

; Clobbers: R0, R1, R2, R3, R4, R5

__femto_sar_i16:
    JZ __femto_sar_i16_done, R2     ; Shift by 0: no-op

    ; Build sign-fill byte in R5 (0x00 if >= 0, 0xFF if < 0)
    CLR R5
    MOVI R3, 0x80
    AND R3, R1, R3
    JZ __femto_sar_i16_chk16, R3
    MOVI R5, 0xFF

__femto_sar_i16_chk16:
    MOVI R3, 16
    JLT __femto_sar_i16_lt16, R2, R3
    MOV R0, R5                      ; Shift >= 16: 0x0000 or 0xFFFF
    MOV R1, R5
    RET

__femto_sar_i16_lt16:
    MOVI R3, 8
    JLT __femto_sar_i16_lt8, R2, R3

    ; 8 <= shift <= 15
    SUB R2, R2, R3                  ; R2 = shift - 8 (0..7)
    JNZ __femto_sar_i16_gt8, R2

    ; Exact shift by 8
    MOV R0, R1
    MOV R1, R5
    RET

__femto_sar_i16_gt8:
    ; 9 <= shift <= 15 (1 <= R2 <= 7)
    SUB R4, R3, R2                  ; R4 = 8 - R2 (1..7)
    SHL R4, R5, R4                  ; Upper sign-fill bits for lo byte
    SHR R0, R1, R2
    OR R0, R0, R4
    MOV R1, R5
    RET

__femto_sar_i16_lt8:
    ; 1 <= shift <= 7
    SUB R4, R3, R2                  ; R4 = 8 - shift (1..7)
    SHL R3, R1, R4                  ; Bits crossing from hi into lo
    SHR R0, R0, R2
    OR R0, R0, R3

    SHL R3, R5, R4                  ; Sign-fill bits for top of hi
    SHR R1, R1, R2
    OR R1, R1, R3

__femto_sar_i16_done:
    RET

; ---  i16 sar end  --- ;
