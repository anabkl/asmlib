%include "asmdefs.inc"

section .text
global C_SYM(ft_strcpy)

; char *ft_strcpy(char *dst, const char *src)
; rdi = dst
; rsi = src
; rax = original dst, returned to caller
; rcx = byte index
; dl  = current byte
C_SYM(ft_strcpy):
    mov     rax, rdi
    xor     rcx, rcx

.copy:
    mov     dl, [rsi + rcx]
    mov     [rdi + rcx], dl
    test    dl, dl
    je      .done
    inc     rcx
    jmp     .copy

.done:
    ret
