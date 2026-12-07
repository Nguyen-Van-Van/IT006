.data
test_pairs:
        .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25522053,   25522053      # N x N
        .word -25522053,  25522053      # (-N) x N

.text
.globl main
main:
        la    $s0, test_pairs
        li    $s1, 5
tn2_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)

        # 1. multu_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        # 2. multu (phan cung)
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        # 3. mult_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        # 4. mult (phan cung)
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, tn2_loop

        li    $v0, 10
        syscall

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit (dich-cong 32 vong)
#   vao: $a0 = so bi nhan, $a1 = so nhan
#   ra : $v0 = 32 bit thap, $v1 = 32 bit cao
#   dung: $t0-$t3
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0              # so bi nhan, nua thap
        move  $t1, $zero            # so bi nhan, nua cao
        move  $v0, $zero            # tich, nua thap
        move  $v1, $zero            # tich, nua cao
        li    $t2, 32
mu_loop:
        andi  $t3, $a1, 1           # kiem tra bit 0 cua so nhan
        beq   $t3, $zero, mu_shift
        addu  $v0, $v0, $t0         # cong nua thap
        sltu  $t3, $v0, $t0         # co nho C tu nua thap
        addu  $v1, $v1, $t1         # cong nua cao
        addu  $v1, $v1, $t3         # cong them bit nho C
mu_shift:
        srl   $t3, $t0, 31          # lay bit 31 cua nua thap truoc khi dich
        sll   $t1, $t1, 1
        or    $t1, $t1, $t3         # chuyen bit 31 sang bit 0 cua nua cao
        sll   $t0, $t0, 1
        srl   $a1, $a1, 1
        addi  $t2, $t2, -1
        bne   $t2, $zero, mu_loop
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau 32 x 32 -> 64 bit
#   vao: $a0, $a1 ; ra: $v0 = 32 bit thap, $v1 = 32 bit cao
#   khung 8 byte: 4($sp) = $ra, 0($sp) = $s0
#----------------------------------------------------------------
mult_sw:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        xor   $s0, $a0, $a1         # bit 31 luu dau cua tich
        bgez  $a0, ms_a
        subu  $a0, $zero, $a0       # |A|
ms_a:   bgez  $a1, ms_b
        subu  $a1, $zero, $a1       # |B|
ms_b:   jal   multu_sw
        bgez  $s0, ms_done
        nor   $v0, $v0, $zero       # bu 2 cua tich 64 bit: dao bit + 1
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        bne   $v0, $zero, ms_done
        addiu $v1, $v1, 1
ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san)
#----------------------------------------------------------------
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