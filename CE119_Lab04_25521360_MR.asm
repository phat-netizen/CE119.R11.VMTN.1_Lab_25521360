.data
pairs: .word 7, 2, -7, 2, 7, -2, -7, -2, 0x80000000, -1
buf:   .space 16
nl:    .asciiz "\n"
.text
main:
    la   $s2, pairs
    li   $s3, 5
m_loop:
    lw   $s0, 0($s2)
    lw   $s1, 4($s2)
    move $a0, $s0
    move $a1, $s1
    jal  div_sw
    move $a0, $v0
    move $a1, $v1
    jal  print_qr
    div  $s0, $s1
    mflo $a0
    mfhi $a1
    jal  print_qr
    addi $s2, $s2, 8
    addi $s3, $s3, -1
    bne  $s3, $zero, m_loop
    li   $a0, 0x80000000
    la   $a1, buf
    jal  itoa
    la   $a0, buf
    li   $v0, 4
    syscall
    la   $a0, nl
    li   $v0, 4
    syscall
    li   $v0, 10
    syscall

#input: $a0 = so bi chia, $a1 = so chia (co dau)
#output: $v0 = thuong, $v1 = so du (cung dau voi so bi chia)
div_sw:
    addi $sp, $sp, -12
    sw   $ra, 8($sp)
    sw   $s0, 4($sp)
    sw   $s1, 0($sp)
    move $s0, $a0
    move $s1, $a1
    bgez $a0, ds_a
    subu $a0, $zero, $a0
ds_a:
    bgez $a1, ds_b
    subu $a1, $zero, $a1
ds_b:
    jal  divu_sw
    xor  $t0, $s0, $s1
    bgez $t0, ds_r
    subu $v0, $zero, $v0
ds_r:
    bgez $s0, ds_done
    subu $v1, $zero, $v1
ds_done:
    lw   $s1, 0($sp)
    lw   $s0, 4($sp)
    lw   $ra, 8($sp)
    addi $sp, $sp, 12
    jr   $ra

#input: $a0 = gia tri (co dau), $a1 = vung dem (>= 12 byte)
#output: $v0 = do dai chuoi (ke ca dau -)
itoa:
    addi $sp, $sp, -8
    sw   $ra, 4($sp)
    sw   $s0, 0($sp)
    move $s0, $zero
    bgez $a0, it_pos
    li   $t0, 45
    sb   $t0, 0($a1)
    addi $a1, $a1, 1
    subu $a0, $zero, $a0
    li   $s0, 1
it_pos:
    jal  utoa
    addu $v0, $v0, $s0
    lw   $s0, 0($sp)
    lw   $ra, 4($sp)
    addi $sp, $sp, 8
    jr   $ra

#input: $a0 = thuong, $a1 = so du
#output: in "thuong so_du" he thap phan roi xuong dong
print_qr:
    move $t0, $a1
    li   $v0, 1
    syscall
    li   $a0, 32
    li   $v0, 11
    syscall
    move $a0, $t0
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
    jr   $ra
    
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
	