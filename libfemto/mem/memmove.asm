; --- memmove n-bytes start --- ;

; Arguments
; R0 = n lo (byte count)
; R1 = n hi
; R2 = src lo
; R3 = src hi
; R4 = dst lo
; R5 = dst hi
; Overlap between src and dst allowed

; Clobbers: R0, R1, R2, R3, R4, R5

__femto_memmove:
    PUSH R6
    PUSH R7

    OR R6, R0, R1
    JZ __femto_memmove_exit, R6         ; n == 0 -> nothing to copy

    MOVI R7, 1                          ; CONST 1

    ; Compare 16-bit unsigned src (R3:R2) vs dst (R5:R4)
    JLT __femto_memmove_bwd, R3, R5     ; src_hi < dst_hi -> backward
    JGT __femto_memmove_fwd, R3, R5     ; src_hi > dst_hi -> forward
    JLT __femto_memmove_bwd, R2, R4     ; src_lo < dst_lo -> backward
    JE  __femto_memmove_exit, R2, R4    ; src == dst -> nothing to copy

__femto_memmove_fwd:
    LOAD  R6, R3, R2
    STORE R6, R5, R4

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
    JNZ __femto_memmove_fwd, R6
    JMP __femto_memmove_exit

__femto_memmove_bwd:
    ; src += n
    ADD R2, R2, R0
    SHR R6, SR, R7
    ADD R3, R3, R1
    ADD R3, R3, R6

    ; dst += n
    ADD R4, R4, R0
    SHR R6, SR, R7
    ADD R5, R5, R1
    ADD R5, R5, R6

__femto_memmove_bwd_loop:
    ; src -= 1
    SUB R2, R2, R7
    SHR R6, SR, R7
    SUB R3, R3, R6

    ; dst -= 1
    SUB R4, R4, R7
    SHR R6, SR, R7
    SUB R5, R5, R6

    LOAD  R6, R3, R2
    STORE R6, R5, R4

    ; n -= 1
    SUB R0, R0, R7
    SHR R6, SR, R7
    SUB R1, R1, R6

    OR R6, R0, R1
    JNZ __femto_memmove_bwd_loop, R6

__femto_memmove_exit:
    POP R7
    POP R6
    RET

; ---  memmove n-bytes end  --- ;
