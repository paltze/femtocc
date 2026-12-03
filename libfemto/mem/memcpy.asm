; --- memcpy n-bytes start --- ;

; Arguments
; R0 = n lo (byte count)
; R1 = n hi
; R2 = src lo
; R3 = src hi
; R4 = dst lo
; R5 = dst hi

; Clobbers: R0, R1, R2, R3, R4, R5

__femto_memcpy:
    PUSH R6
    PUSH R7

    OR R6, R0, R1
    JZ __femto_memcpy_exit, R6      ; n == 0 -> nothing to copy

    MOVI R7, 1                      ; CONST 1

__femto_memcpy_loop:
    LOAD  R6, R3, R2                ; R6 <- mem[(src_hi << 8) | src_lo]
    STORE R6, R5, R4                ; mem[(dst_hi << 8) | dst_lo] <- R6

    ; src += 1
    ADD R2, R2, R7
    SHR R6, SR, R7
    ADD R3, R3, R6

    ; dst += 1
    ADD R4, R4, R7
    SHR R6, SR, R7
    ADD R5, R5, R6

    ; n -= 1
    SUB R0, R0, R7
    SHR R6, SR, R7
    SUB R1, R1, R6

    OR R6, R0, R1
    JNZ __femto_memcpy_loop, R6

__femto_memcpy_exit:
    POP R7
    POP R6
    RET

; ---  memcpy n-bytes end  --- ;
