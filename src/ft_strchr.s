%include "asmdefs.inc"

section .text
global C_SYM(ft_strchr)

; char *ft_strchr(const char *s, int c)
; rdi = string cursor
; sil = target character
; al  = stable target byte
; dl  = current byte
; rax = matching pointer or NULL
C_SYM(ft_strchr):
    mov     al, sil

.scan:
    mov     dl, [rdi]
    cmp     dl, al
    je      .found
    test    dl, dl
    je      .not_found
    inc     rdi
    jmp     .scan

.found:
    mov     rax, rdi
    ret

.not_found:
    xor     rax, rax
    ret
