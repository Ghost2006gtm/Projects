.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== COPY STRING TO DESTINATION ===$',10,13
    MSG_IN    DB 10,13,'Enter Source String: $'
    MSG_SRC   DB 10,13,'Source String      = $'
    MSG_DST   DB 10,13,'Copied Destination = $'

    SRC_BUF   DB 80
    SRC_LEN   DB ?
    SRC_STR   DB 80 DUP('$')

    DST_STR   DB 80 DUP('$')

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

    LEA DX, SRC_BUF
    MOV AH, 0AH
    INT 21H

    ; Copy using string primitives
    MOV CL, SRC_LEN
    MOV CH, 0
    CMP CX, 0
    JE DISPLAY_COPY

    LEA SI, SRC_STR
    LEA DI, DST_STR
    CLD
    REP MOVSB

DISPLAY_COPY:
    ; Null/DOS terminate destination
    MOV AL, SRC_LEN
    MOV AH, 0
    LEA DI, DST_STR
    ADD DI, AX
    MOV BYTE PTR [DI], '$'

    LEA DX, MSG_SRC
    MOV AH, 09H
    INT 21H
    LEA DX, SRC_STR
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_DST
    MOV AH, 09H
    INT 21H
    LEA DX, DST_STR
    MOV AH, 09H
    INT 21H

    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN