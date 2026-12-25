bits 64
default rel

section .text
global adx1_entry
extern ngn_main

adx1_entry:
    sub rsp, 40
    call ngn_main
    add rsp, 40
    ret
