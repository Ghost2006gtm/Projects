.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== RECURSIVE FACTORIAL ===$',10,13
    MSG_IN    DB 10,13,'Enter N (0 to 8): $'
    MSG_RES   DB 10,13,'Factorial N! (16-bit hex) = $'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_IN
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV AH, 0               ; AX now holds N

    ; Call recursive routine (N is already in AX)
    CALL FACT
    ; Return value (N!) is in AX

    PUSH AX
    LEA DX, MSG_RES
    MOV AH, 09H
    INT 21H
    POP AX
    CALL PRINT_HEX_16

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =============================================================
; RECURSIVE FACTORIAL PROCEDURE: N! -> AX
; Input:  AX = N
; Output: AX = N!
; =============================================================
FACT PROC
    CMP AX, 0001H
    JBE BASE
    PUSH AX                 ; Save current N on stack
    DEC AX                  ; AX = N - 1
    CALL FACT               ; Recursive call: returns (N-1)! in AX
    POP BX                  ; Restore original N into BX
    MUL BX                  ; AX = AX * BX -> (N-1)! * N
    RET

BASE: 
    MOV AX, 0001H           ; Base case: 0! = 1, 1! = 1
    RET
FACT ENDP

; =============================================================
; HELPER PROCEDURES
; =============================================================

PRINT_HEX_8 PROC
    PUSH AX
    PUSH BX
    MOV BL, AL
    SHR AL, 1
    SHR AL, 1
    SHR AL, 1
    SHR AL, 1
    CALL PRINT_NIBBLE
    MOV AL, BL
    AND AL, 0FH
    CALL PRINT_NIBBLE
    POP BX
    POP AX
    RET
PRINT_HEX_8 ENDP

PRINT_HEX_16 PROC
    PUSH AX
    MOV AL, AH
    CALL PRINT_HEX_8
    POP AX
    CALL PRINT_HEX_8
    RET
PRINT_HEX_16 ENDP

PRINT_NIBBLE PROC
    CMP AL, 9
    JLE NIBBLE_DIGIT
    ADD AL, 'A' - 10
    JMP DISPLAY_NIBBLE
NIBBLE_DIGIT:
    ADD AL, '0'
DISPLAY_NIBBLE:
    MOV DL, AL
    MOV AH, 02H
    INT 21H
    RET
PRINT_NIBBLE ENDP

END MAIN
