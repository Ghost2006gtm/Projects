.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== FIBONACCI SERIES ===$',10,13
    MSG_N     DB 10,13,'Enter number of terms n (1 to 9): $'
    MSG_SER   DB 10,13,'Fibonacci series: $'
    SPACE     DB ' $'

    N_TERMS   DW ?
    TERM1     DW 0000H
    TERM2     DW 0001H

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_N
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV AH, 0
    MOV N_TERMS, AX

    LEA DX, MSG_SER
    MOV AH, 09H
    INT 21H

    MOV CX, N_TERMS
    CMP CX, 0
    JE EXIT_PROG

    ; Term 1 = 0
    MOV AX, TERM1
    CALL PRINT_HEX_16
    CALL PRINT_SPACE
    DEC CX
    JZ EXIT_PROG

    ; Term 2 = 1
    MOV AX, TERM2
    CALL PRINT_HEX_16
    CALL PRINT_SPACE
    DEC CX
    JZ EXIT_PROG

FIB_LOOP:
    MOV AX, TERM1
    ADD AX, TERM2
    PUSH AX             ; Next term
    CALL PRINT_HEX_16
    CALL PRINT_SPACE

    MOV BX, TERM2
    MOV TERM1, BX       ; Term1 = Term2
    POP AX
    MOV TERM2, AX       ; Term2 = Next term
    LOOP FIB_LOOP

EXIT_PROG:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =============================================================
; HELPER PROCEDURES
; =============================================================

PRINT_SPACE PROC
    LEA DX, SPACE
    MOV AH, 09H
    INT 21H
    RET
PRINT_SPACE ENDP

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