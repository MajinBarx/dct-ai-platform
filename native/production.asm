; Win64, DCT build 27358307 only. Both sites already reserve shadow space.
; ModKit matches the original instructions and owns apply and rollback.
extern contribute:proc
extern serve:proc
public rackSite, platformSite
.code
ifdef ACCOUNTING_TEST
; Exercise the actual register handoff with isolated fixture buffers.
testRack proc
    push rbx
    push r13
    sub rsp,56
    movdqu [rsp+32],xmm10
    movaps xmm10,xmm1
    mov rbx,r8
    mov r13,r9
endif
rackSite label byte
    movaps xmm1, xmm10
    mov r8, rbx
    mov r9, r13
    mov rax, offset contribute
    call rax
    db (33 - ($ - rackSite)) dup (90h)

ifdef ACCOUNTING_TEST
    movdqu xmm10,[rsp+32]
    add rsp,56
    pop r13
    pop rbx
    ret
testRack endp
testPlatform proc
    push rsi
    push rdi
    sub rsp,40
    mov rsi,rcx
endif
platformSite label byte
    mov rcx, rsi
    mov rax, offset serve
    call rax
    mov rdi, rax
    db (60 - ($ - platformSite)) dup (90h)
    ; Rejoin the normal paid-count path, skipping the failed company debit.
    db 0EBh, 21h
ifdef ACCOUNTING_TEST
    db 33 dup (0CCh)
    mov rax,rdi
    add rsp,40
    pop rdi
    pop rsi
    ret
testPlatform endp
endif
end
