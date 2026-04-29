%include "asmdefs.inc"

section .text
global C_SYM(ft_strcmp)

; int ft_strcmp(const char *s1, const char *s2)
; rdi = s1
; rsi = s2
; rcx = byte index
; eax = unsigned byte from s1 and final return value
; edx = unsigned byte from s2
C_SYM(ft_strcmp):
    xor     rcx, rcx

.loop:
    movzx   eax, byte [rdi + rcx]
    movzx   edx, byte [rsi + rcx]
    cmp     al, dl
    jne     .different
    test    al, al
    je      .equal
    inc     rcx
    jmp     .loop

.different:
    sub     eax, edx
    ret

.equal:
    xor     eax, eax
    ret
