    # multiply, divide, and bit-count ALU ops (register ops 22-31, immediate op 22)
    .text

    .global _start
_start:
    mul   r1, r2, r3
    mulh  r4, r5, r6
    mulhu r7, r8, r9
    div   r10, r11, r12
    divu  r13, r14, r15
    mod   r16, r17, r18
    modu  r19, r20, r21
    clz   r22, r23
    ctz   r24, r25
    popc  r26, r27
    mul   r31, r30, r29
    mul   r1, r2, 10
    mul   r3, r4, -1
    mul   r5, r6, 2047
    mul   r7, r8, -2048
    mul   r9, r10, 0x7F
