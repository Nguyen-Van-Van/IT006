.data
div_pairs:
        .word 100,        7
        .word 0xFFFFFFFF, 10
        .word 7,          10
        .word 25522053,   10            # N : 10
        .word 12345,      0

utoa_vals:
        .word 0, 7, 10, 4294967295, 25522053, 1000000003

buf:    .space 16

.text
.globl main
main:
        # --- Phan 1: Kiem thu divu_sw vs divu ---
        la    $s0, div_pairs
        li    $s1, 5
tn3_div_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)

        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair

        divu  $s2, $s3
        mflo  $a0
        mfhi  $a1
        jal   print_pair

        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, tn3_div_loop

        # --- Phan 2: Kiem thu utoa vs syscall 36 ---
        la    $s0, utoa_vals
        li    $s1, 6
tn3_utoa_loop:
        lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa

        la    $a0, buf
        li    $v0, 4
        syscall
        li    $a0, 32               # ' '
        li    $v0, 11
        syscall
        li    $a0, 47               # '/'
        li    $v0, 11
        syscall
        li    $a0, 32               # ' '
        li    $v0, 11
        syscall
        move  $a0, $s2
        li    $v0, 36               # in so nguyen khong dau
        syscall
        li    $a0, 10               # '\n'
        li    $v0, 11
        syscall

        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        bne   $s1, $zero, tn3_utoa_loop

        li    $v0, 10
        syscall

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 bit theo giai thuat trong slide (33 buoc)
#   vao: $a0 = so bi chia, $a1 = so chia
#   ra : $v0 = thuong, $v1 = so du ; chia 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   dung: $t0-$t5
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, du_start
        li    $v0, -1
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0              # so du 64 bit = ($t1:$t0)
        move  $t1, $zero
        move  $t2, $zero            # so chia 64 bit = ($t3:$t2), dat o nua cao
        move  $t3, $a1
        move  $v0, $zero            # thuong
        li    $t4, 33
du_loop:
        sll   $v0, $v0, 1           # dich trai thuong 1 bit
        sltu  $t5, $t1, $t3         # kiem tra so du < so chia (64 bit)
        bne   $t5, $zero, du_next
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_next
du_sub:
        sltu  $t5, $t0, $t2         # bit muon tu nua thap
        subu  $t0, $t0, $t2         # so du = so du - so chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1           # bit 0 thuong = 1
du_next:
        sll   $t5, $t3, 31          # dich phai so chia 64 bit
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addi  $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
#   vao: $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra : $v0 = so chu so
#   khung 16 byte: $ra, $s0, $s1, $s2
#----------------------------------------------------------------
utoa:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
ut_loop:
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0
        addi  $t0, $v1, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, ut_loop

        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)         # byte 0 ket thuc chuoi

        move  $a0, $s1              # dao chuoi tu chi so 0 den s2 - 1
        move  $a1, $zero
        addi  $a2, $s2, -1
        jal   rev_range

        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# rev_range (tu LAB 03): dao nguoc doan ky tu [l, r] trong chuoi
#   vao: $a0 = dia chi chuoi, $a1 = l, $a2 = r
#   dung: $t0-$t3
#----------------------------------------------------------------
rev_range:
        bge   $a1, $a2, rr_done
        addu  $t0, $a0, $a1
        addu  $t1, $a0, $a2
        lb    $t2, 0($t0)
        lb    $t3, 0($t1)
        sb    $t3, 0($t0)
        sb    $t2, 0($t1)
        addi  $a1, $a1, 1
        addi  $a2, $a2, -1
        j     rev_range
rr_done:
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