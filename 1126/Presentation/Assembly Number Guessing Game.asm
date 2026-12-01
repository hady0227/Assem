.386
.model flat, stdcall
option casemap:none

; Windows 콘솔 입출력 함수
GetStdHandle PROTO STDCALL :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :PTR BYTE, :DWORD, :PTR DWORD, :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :PTR BYTE, :DWORD, :PTR DWORD, :DWORD
ExitProcess PROTO STDCALL :DWORD

includelib kernel32.lib

STD_INPUT_HANDLE  EQU -10
STD_OUTPUT_HANDLE EQU -11

; 문자열 출력 매크로
PRINT MACRO message
    INVOKE WriteConsoleA, hOut, ADDR message, SIZEOF message, ADDR bytesWritten, 0
ENDM

.data
hIn          DWORD ?
hOut         DWORD ?
bytesRead    DWORD ?
bytesWritten DWORD ?

answer       BYTE 7
inputBuffer  BYTE 8 DUP(0)

msgWelcome BYTE "==========================",13,10
           BYTE "   NUMBER GUESSING GAME",13,10
           BYTE "==========================",13,10,13,10

msgPrompt  BYTE "Guess a number (1~9): "
msgUp      BYTE "UP! Try a bigger number.",13,10,13,10
msgDown    BYTE "DOWN! Try a smaller number.",13,10,13,10
msgCorrect BYTE "Correct! You win!",13,10
msgInvalid BYTE "Invalid input! Enter 1~9 only.",13,10,13,10

.code

main PROC C

    ; 콘솔 입력 및 출력 핸들 가져오기
    INVOKE GetStdHandle, STD_INPUT_HANDLE
    mov hIn, eax

    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov hOut, eax

    PRINT msgWelcome

InputLoop:

    ; 숫자 입력 안내
    PRINT msgPrompt

    ; 사용자 입력 받기
    INVOKE ReadConsoleA, hIn, ADDR inputBuffer, 7, ADDR bytesRead, 0

    ; 한 자리 숫자와 Enter만 입력했는지 확인
    cmp bytesRead, 3
    jne InvalidInput

    ; 입력값이 1보다 작은지 확인
    mov al, inputBuffer
    cmp al, '1'
    jb InvalidInput

    ; 입력값이 9보다 큰지 확인
    cmp al, '9'
    ja InvalidInput

    ; 문자 '0'을 빼서 숫자로 변환
    sub al, '0'

    ; 입력값과 정답 비교
    cmp al, answer

    je Correct
    jb TooLow
    ja TooHigh

TooLow:
    PRINT msgUp
    jmp InputLoop

TooHigh:
    PRINT msgDown
    jmp InputLoop

InvalidInput:
    PRINT msgInvalid
    jmp InputLoop

Correct:
    PRINT msgCorrect

    INVOKE ExitProcess, 0

main ENDP

END main