.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== SUBSTRING SEARCH ===$',10,13
    MSG_MAIN  DB 10,13,'Enter Main String: $'
    MSG_SUB   DB 10,13,'Enter Substring to search: $'
    MSG_FOUND DB 10,13,'Substring FOUND at index (0-based Hex) = $'
    MSG_NF    DB 10,13,'Substring NOT FOUND in main string.$'

    BUF_M     DB 80
    LEN_M     DB ?
    STR_M     DB 80 DUP('$')

    BUF_S     DB 80
    LEN_S     DB ?
    STR_S     DB 80 DUP('$')

    MATCH_IDX DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; Read Main String
    LEA DX, MSG_MAIN
    MOV AH, 09H
    INT 21H
    LEA DX, BUF_M
    MOV AH, 0AH
    INT 21H

    ; Read Substring
    LEA DX, MSG_SUB
    MOV AH, 09H
    INT 21H
    LEA DX, BUF_S
    MOV AH, 0AH
    INT 21H

    ; If Substring is longer than Main string, it cannot be found
    MOV AL, LEN_M
    CMP AL, LEN_S
    JB NOT_FOUND

    ; Outer loop count = (LEN_M - LEN_S + 1)
    SUB AL, LEN_S
    INC AL
    MOV CL, AL
    MOV CH, 0
    MOV BX, 0               ; BX is current match index

SEARCH_OUTER:
    PUSH CX
    LEA SI, STR_M
    ADD SI, BX              ; SI points to main string candidate start
    LEA DI, STR_S           ; DI points to substring

    MOV CL, LEN_S
    MOV CH, 0
    CLD
    REPE CMPSB
    JE MATCH_FOUND

    INC BX
    POP CX
    LOOP SEARCH_OUTER
    JMP NOT_FOUND

MATCH_FOUND:
    POP CX
    MOV MATCH_IDX, BX
    LEA DX, MSG_FOUND
    MOV AH, 09H
    INT 21H
    MOV AX, MATCH_IDX
    CALL PRINT_HEX_16
    JMP EXIT_PROG

NOT_FOUND:
    LEA DX, MSG_NF
    MOV AH, 09H
    INT 21H

EXIT_PROG:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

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