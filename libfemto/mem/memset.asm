; --- memset n-bytes start --- ;

; Arguments
; R0 = n lo (byte count)
; R1 = n hi
; R2 = x (byte value to set)
; R3 = dst lo
; R4 = dst hi

; Clobbers: R0, R1, R3, R4, R5

__femto_memset:
    OR R5, R0, R1
    JZ __femto_memset_exit, R5      ; n == 0 -> nothing to set

__femto_memset_loop:
    STORE R2, R4, R3                ; mem[(dst_hi << 8) | dst_lo] <- x

    ; dst += 1
    MOVI R5, 1
    ADD R3, R3, R5
    SHR R5, SR, R5
    ADD R4, R4, R5

    ; n -= 1
    MOVI R5, 1
    SUB R0, R0, R5
    SHR R5, SR, R5
    SUB R1, R1, R5

    OR R5, R0, R1
    JNZ __femto_memset_loop, R5

__femto_memset_exit:
    RET

; ---  memset n-bytes end  --- ;
