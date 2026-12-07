.data
A: .word 0x7FFFFFFF 0xFFFFFFFF 0x80000000 0x00000001 0x7FFFFFF0 
B: .word 0x00000001 0x00000001 0x80000000 0x00000002 0x00000020

.text
.globl main
main:
	li $t0, 0x7FFFFFFF
	li $t1, 0x00000001
	add $t2, $t0, $t1
	la $s0, A
	la $s1, B
	li $s2, 5	#n==5
loop:
	lw $a0, 0($s0)
	lw $a1, 0($s1)
	beq $s2, $zero, end_loop
	addi $s2, $s2, -1
			
	jal add_flags
	move $a0, $v0
	move $a1, $v1
	jal print_pair
	
	addi $s0, $s0, 4
	addi $s1, $s1, 4
	j loop
end_loop:

	li $v0, 10
	syscall
#input: $a0, $a1: so A, B
#output: $v0 = sum(A+B), $v1= C+2V
add_flags:
	addu $v0,$a0,$a1
	li $v1, 0
	sltu $t0, $v0, $a0	#tinh C
	
	xor $t1, $v0, $a0	
	xor $t2, $v0, $a1
	and $t3, $t1, $t2
	srl $t4, $t3, 31
	sll $t5, $t4, 1		#V*2
	or $v1, $t5,$t0 
	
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
