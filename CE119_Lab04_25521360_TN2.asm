.data

.text
.globl main
main:
	li $s0,25521360
	li $s1,25521360
	
	move $a0, $s0
	move $a1, $s1
	jal multu_sw
	
	move $a0, $v1
	move $a1, $v0
	jal  print_pair
	
	move $a0, $s0
	move $a1, $s1
	jal mult_sw
	
	move $a0, $v1
	move $a1, $v0
	jal  print_pair
	
	li $v0, 10
	syscall
#input: $a0, $a1 la so a, b
#output: $v0,$v1 la LO,HI
multu_sw:
	move $v0, $zero
	move $v1, $zero 
	move $t0,$zero	#luu HI so bi nhan
	move $t1, $a0	#luu LO so bi nhan
	li $t2,32
loop_u:
	andi $t3, $a1, 1
	beq $t3, $zero, skip_mul_u
	addu $v0, $v0, $t1
	sltu $t4, $v0, $t1	#tinh C
	addu $v1, $v1, $t4	#cong C
	addu $v1, $v1, $t0
skip_mul_u:
	srl $a1, $a1, 1
	srl $t5, $t1, 31	#lay bit 32 cua LO
	sll $t1, $t1, 1		#dich LO
	sll $t0, $t0, 1		#dich HI
	or $t0, $t0,$t5		#cong 1 (neu co)
	addi $t2, $t2, -1	#i--
	bne $t2, $zero, loop_u
	jr $ra

#input: $a0, $a1 la so a, b
#output: $v0,$v1 la LO,HI	
mult_sw:
	addi $sp, $sp, -8
	sw $s0, 0($sp)
	sw $ra, 4($sp)
	srl $t0, $a0, 31
	srl $t1, $a1, 31
	xor $s0, $t1, $t0

	bgez $a0, abs_a
	subu $a0, $zero, $a0
abs_a: 	bgez $a1, abs_b
	subu $a1, $zero, $a1
abs_b:

	jal multu_sw
	beq $s0, $zero, mult_sw_end
	nor   $v0, $v0, $zero
	nor   $v1, $v1, $zero
	addiu $v0, $v0, 1
	bne   $v0, $zero, mult_sw_end   # n?a th?p khác 0 th? không có nh?
	addiu $v1, $v1, 1
mult_sw_end:
	lw $s0, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8
	jr $ra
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
