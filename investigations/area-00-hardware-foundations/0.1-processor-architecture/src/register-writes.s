.section .text
.global _start

_start:
    movabsq $0x123456789ABCDEF0, %rax

    movb $0x11, %al
    movb $0x22, %ah
    movw $0x3344, %ax
    movl $0x55667788, %eax

    # Terminate the program
    movq $60, %rax
    movq $0, %rdi
    syscall

.section .note.GNU-stack,"",@progbits
