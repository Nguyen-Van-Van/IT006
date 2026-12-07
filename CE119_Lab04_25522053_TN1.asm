.data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0x40000000, 0x3FFFFFFF

.text
.globl main
main:
        la $s0, pairs
        li $s1, 5
tn1_loop:
        lw $a0, 0($s0)
        lw $a1, 4($s0)
        jal add_flags
        move $a0, $v0
        move $a1, $v1
        jal print_pair
        addi $s0, $s0, 8
        addi $s1, $s1, -1
        bne $s1, $zero, tn1_loop

        li $v0, 10
        syscall

# $a0 = A
# $a1 = B
# $v0 = A + B
# $v1 = C + 2V

add_flags:
        addu $v0, $a0, $a1
        sltu $t0, $v0, $a0	# C = 1 neu tong khong dau < A
        xor $t1, $a0, $v0	# bit 31 = 1 neu A khac dau tong
        xor $t2, $a1, $v0	# bit 31 = 1 neu B khac dau tong
        and $t1, $t1, $t2	# ca A va B deu khac dau tong -> V = 1
        srl $t1, $t1, 31	# dua bit V ve bit 0
        sll $t1, $t1, 1		# 2V
        or $v1, $t0, $t1	# $v1 = C + 2*V
        jr $ra

print_pair:
        move  $t9, $a1
        li    $v0, 34
        syscall
        li    $a0, 32
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra