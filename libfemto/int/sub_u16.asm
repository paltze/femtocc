; --- u16 sub start --- ;

; Arguments
; R0 = a lo
; R1 = a hi
; R2 = b lo
; R3 = b hi

; Return
; R0 = diff lo
; R1 = diff hi
; R2 = borrow out (1 if a < b, 0 otherwise)

; Clobbers: R0, R1, R2, R4, R5

__femto_sub_u16:
    MOVI R4, 1              ; Shift amount to extract SR borrow bit (0x2)

    ; Subtract low bytes and capture borrow immediately
    SUB R0, R0, R2
    SHR R5, SR, R4          ; R5 = borrow from low byte (0 or 1)

    ; Subtract high bytes and capture borrow immediately
    SUB R1, R1, R3
    SHR R2, SR, R4          ; R2 = borrow from (a_hi - b_hi)

    ; Propagate low borrow into high byte
    SUB R1, R1, R5
    SHR R5, SR, R4          ; R5 = borrow from (diff_hi - low_borrow)

    OR R2, R2, R5           ; Combined borrow out
    RET

; ---  u16 sub end  --- ;
