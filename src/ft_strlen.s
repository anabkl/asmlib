%include "asmdefs.inc"

section .text
global C_SYM(ft_strlen)

; size_t ft_strlen(const char *s)
; rdi = s
; rax = length counter and return value
C_SYM(ft_strlen):
    xor     rax, rax

.loop:
    cmp     byte [rdi + rax], 0
    je      .done
    inc     rax
    jmp     .loop

.done:
    ret
