%include "asmdefs.inc"

section .text
global C_SYM(ft_memset)

; void *ft_memset(void *s, int c, size_t n)
; rdi = destination buffer
; esi = fill byte in low 8 bits
; rdx = number of bytes
; rax = original destination, returned to caller
; rcx = loop counter
; r8b = stable copy of the fill byte
C_SYM(ft_memset):
    mov     rax, rdi
    mov     r8b, sil
    mov     rcx, rdx

    test    rcx, rcx
    je      .done

.fill:
    mov     [rdi], r8b
    inc     rdi
    dec     rcx
    jne     .fill

.done:
    ret
