%include "asmdefs.inc"

section .text
global C_SYM(ft_write)
extern EXT_ERRNO

; ssize_t ft_write(int fd, const void *buf, size_t count)
; rdi = fd
; rsi = buf
; rdx = count
; rax = syscall number, then return value
; rcx/r11 are clobbered by syscall
C_SYM(ft_write):
    mov     rax, SYS_WRITE
    syscall

%ifdef MACOS
    jc      .error
    ret

.error:
    push    rax
    CALL_EXTERN EXT_ERRNO
    pop     rcx
    mov     dword [rax], ecx
    mov     rax, -1
    ret
%else
    cmp     rax, -4095
    jae     .error
    ret

.error:
    neg     rax
    push    rax
    CALL_EXTERN EXT_ERRNO
    pop     rcx
    mov     dword [rax], ecx
    mov     rax, -1
    ret
%endif
