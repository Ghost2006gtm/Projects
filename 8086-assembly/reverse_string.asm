.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== STRING LENGTH & REVERSE ===$',10,13
    MSG_IN    DB 10,13,'Enter string: $'
    MSG_LEN   DB 10,13,'String Length (Hex) = $'
    MSG_REV   DB 10,13,'Reversed String     = $'

    BUFFER    DB 80
    ACT_LEN   DB ?
    STR_DATA  DB 80 DUP('$')
    REV_STR   DB 80 DUP('$')

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_IN
    MOV AH, 09H
    INT 21H

    ; Buffered input (INT 21H, AH = 0AH)
    LEA DX, BUFFER
    MOV AH, 0AH
    INT 21H

    ; Display String Length
    LEA DX, MSG_LEN
    MOV AH, 09H
    INT 21H
    MOV AL, ACT_LEN
    MOV AH, 00H
    CALL PRINT_HEX_16

    ; Check if string is empty
    MOV CL, ACT_LEN
    MOV CH, 0
    CMP CX, 0
    JE EXIT_PROG

    ; Reverse String into REV_STR
    LEA SI, STR_DATA
    ADD SI, CX
    DEC SI              ; SI points to last character of input
    LEA DI, REV_STR

REV_LOOP:
    MOV AL, [SI]
    MOV [DI], AL
    DEC SI
    INC DI
    LOOP REV_LOOP

    MOV BYTE PTR [DI], '$'

    ; Display Reversed String
    LEA DX, MSG_REV
    MOV AH, 09H
    INT 21H
    LEA DX, REV_STR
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