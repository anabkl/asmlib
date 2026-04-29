%include "asmdefs.inc"

section .text
global C_SYM(ft_memcpy)

; void *ft_memcpy(void *dst, const void *src, size_t n)
; rdi = dst
; rsi = src
; rdx = number of bytes
; rax = original dst, returned to caller
; rcx = byte index
; r8b = current byte
C_SYM(ft_memcpy):
    mov     rax, rdi
    xor     rcx, rcx

    test    rdx, rdx
    je      .done

.copy:
    mov     r8b, [rsi + rcx]
    mov     [rdi + rcx], r8b
    inc     rcx
    cmp     rcx, rdx
    jb      .copy

.done:
    ret
