.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== OCCURRENCES OF A STRING ===$',10,13
    MSG_MAIN  DB 10,13,'Enter Main String: $'
    MSG_SUB   DB 10,13,'Enter String to count: $'
    MSG_RES   DB 10,13,'Number of Occurrences (Hex) = $'

    BUF_M     DB 80
    LEN_M     DB ?
    STR_M     DB 80 DUP('$')

    BUF_S     DB 80
    LEN_S     DB ?
    STR_S     DB 80 DUP('$')

    COUNT     DW 0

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

    ; Read Pattern/Sub-String
    LEA DX, MSG_SUB
    MOV AH, 09H
    INT 21H
    LEA DX, BUF_S
    MOV AH, 0AH
    INT 21H

    ; If pattern is longer than main, count is 0
    MOV AL, LEN_M
    CMP AL, LEN_S
    JB DISPLAY_RES

    ; If pattern is empty, count is 0
    MOV AL, LEN_S
    CMP AL, 0
    JE DISPLAY_RES

    ; Loop limit = LEN_M - LEN_S + 1
    MOV AL, LEN_M
    SUB AL, LEN_S
    INC AL
    MOV CL, AL
    MOV CH, 0
    MOV BX, 0               ; Starting index

OCCUR_LOOP:
    PUSH CX
    LEA SI, STR_M
    ADD SI, BX
    LEA DI, STR_S

    MOV CL, LEN_S
    MOV CH, 0
    CLD
    REPE CMPSB
    JNE NEXT_POS

    INC COUNT               ; Increment match count

NEXT_POS:
    INC BX
    POP CX
    LOOP OCCUR_LOOP

DISPLAY_RES:
    LEA DX, MSG_RES
    MOV AH, 09H
    INT 21H
    MOV AX, COUNT
    CALL PRINT_HEX_16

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