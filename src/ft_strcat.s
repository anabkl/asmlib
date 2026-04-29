%include "asmdefs.inc"

section .text
global C_SYM(ft_strcat)

; char *ft_strcat(char *dst, const char *src)
; rdi = destination cursor
; rsi = source cursor
; rax = original destination, returned to caller
; dl  = current source byte
C_SYM(ft_strcat):
    mov     rax, rdi

.find_end:
    cmp     byte [rdi], 0
    je      .copy
    inc     rdi
    jmp     .find_end

.copy:
    mov     dl, [rsi]
    mov     [rdi], dl
    inc     rsi
    inc     rdi
    test    dl, dl
    jne     .copy
    ret
