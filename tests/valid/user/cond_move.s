    # cmov<cc> rA, rB and set<cc> rA for every condition code
    .text

    .global _start
_start:
    cmovz   r1, r2
    cmovnz  r3, r4
    cmovs   r5, r6
    cmovns  r7, r8
    cmovc   r9, r10
    cmovnc  r11, r12
    cmovo   r13, r14
    cmovno  r15, r16
    cmovps  r17, r18
    cmovnps r19, r20
    cmovg   r21, r22
    cmovge  r23, r24
    cmovl   r25, r26
    cmovle  r27, r28
    cmova   r29, r30
    cmovae  r31, r0
    cmovb   r1, r31
    cmovbe  r2, r3
    setz    r1
    setnz   r2
    sets    r3
    setns   r4
    setc    r5
    setnc   r6
    seto    r7
    setno   r8
    setps   r9
    setnps  r10
    setg    r11
    setge   r12
    setl    r13
    setle   r14
    seta    r15
    setae   r16
    setb    r17
    setbe   r31
