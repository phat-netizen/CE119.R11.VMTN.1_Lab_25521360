.data
vals:	.word 0, 7, 10, 0xFFFFFFFF, 25521360, 1000000000   # 1000000000 + d, d = 0
buf:	.space 16
sep:	.asciiz " / "
nl:	.asciiz "\n"

.text
main:
 	li   $a0, 7
   	la   $a1, buf
	jal  utoa
    	li   $v0, 10
    	syscall

#input: $a0 = so bi chia, $a1 = so chia (khong dau)
#output: $v0 = thuong, $v1 = so du (chia 0: $v0 = 0xFFFFFFFF, $v1 = $a0)
divu_sw:
	bne  $a1, $zero, du_start
	li   $v0, -1
	move $v1, $a0
	jr   $ra
du_start:
	move $t0, $a0
	move $t1, $zero
	move $t2, $zero
	move $t3, $a1
	move $v0, $zero
	li   $t4, 33
du_loop:
	sll  $v0, $v0, 1
	sltu $t5, $t1, $t3
	bne  $t5, $zero, du_next
	bne  $t1, $t3, du_sub
	sltu $t5, $t0, $t2
	bne  $t5, $zero, du_next
du_sub:
	sltu $t5, $t0, $t2
	subu $t0, $t0, $t2
	subu $t1, $t1, $t3
	subu $t1, $t1, $t5
	ori  $v0, $v0, 1
du_next:
	sll  $t5, $t3, 31
	srl  $t2, $t2, 1
	or   $t2, $t2, $t5
	srl  $t3, $t3, 1
	addi $t4, $t4, -1
	bne  $t4, $zero, du_loop
	move $v1, $t0
	jr   $ra

#input: $a0 = gia tri (khong dau), $a1 = dia chi vung dem (>= 11 byte)
#output: $v0 = so chu so, vung dem chua chuoi thap phan ket thuc bang byte 0
utoa:
    addi $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)
    move $s0, $a0
    move $s1, $a1
    move $s2, $zero
ut_loop:
    move $a0, $s0
    li   $a1, 10
    jal  divu_sw
    move $s0, $v0
    addi $t0, $v1, 48
    addu $t1, $s1, $s2
    sb   $t0, 0($t1)
    addi $s2, $s2, 1
    bne  $s0, $zero, ut_loop
    addu $t1, $s1, $s2
    sb   $zero, 0($t1)
    move $a0, $s1
    move $a1, $zero
    addi $a2, $s2, -1
    jal  rev_range
    move $v0, $s2
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
    jr   $ra
   
#input: $a0 = gia tri (khong dau), $a1 = dia chi vung dem (>= 11 byte)
#output: $v0 = so chu so (giong utoa, nhung dung divu phan cung)
utoa_hw:
	addi $sp, $sp, -16
	sw   $ra, 12($sp)
	sw   $s0, 8($sp)
	sw   $s1, 4($sp)
	sw   $s2, 0($sp)
	move $s0, $a0
	move $s1, $a1
	move $s2, $zero
uh_loop:
	li   $t2, 10
	divu $s0, $t2		# dang hai toan hang
	mflo $s0		# thuong
	mfhi $t0		# so du
	addi $t0, $t0, 48
	addu $t1, $s1, $s2
	sb   $t0, 0($t1)
	addi $s2, $s2, 1
	bne  $s0, $zero, uh_loop
	addu $t1, $s1, $s2
	sb   $zero, 0($t1)
	move $a0, $s1
	move $a1, $zero
	addi $a2, $s2, -1
	jal  rev_range
	move $v0, $s2
	lw   $s2, 0($sp)
	lw   $s1, 4($sp)
	lw   $s0, 8($sp)
	lw   $ra, 12($sp)
	addi $sp, $sp, 16
	jr   $ra
	
	
#input: $a0 = dia chi chuoi, $a1 = l, $a2 = r
#output: dao cac byte tu vi tri l den r ngay tai cho
rev_range:
	addu $t0, $a0, $a1
	addu $t1, $a0, $a2
rv_loop:
	slt  $t2, $t0, $t1
	beq  $t2, $zero, rv_done
	lb   $t3, 0($t0)
	lb   $t4, 0($t1)
	sb   $t4, 0($t0)
	sb   $t3, 0($t1)
	addi $t0, $t0, 1
	addi $t1, $t1, -1
	j    rv_loop
rv_done:
	jr   $ra
	
#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
