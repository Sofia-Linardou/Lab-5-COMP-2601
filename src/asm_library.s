// For more information regarding assembler directives look here:
// https://sourceware.org/binutils/docs/as/ARM-Directives.html

    .text  // what follows goes in ROM
    .syntax unified // use the more modern form of ARM assembly language
    .cpu cortex-m0plus // which model CPU we have
    .thumb 
    
	// various constants for code that follows
  .equ ODR,0x14
	.equ IDR,0x10
	.equ GPIOB,0x50000400
	.equ RCC,0x40021000
  .equ IOPENR, 0x2C

	// mark symbols as being globally visible	
    .global asm_delay  // allow other project elements link to the symbol asm_delay
    .global asm_setPortBit  // allow other project elements link to the symbol asm_setPortBit
    .global asm_clearPortBit
    .global asm_blinkOnce
    .global asm_buttonPressed
    .global asm_blinkOnce
    .global asm_blinkLoop

asm_blinkLoop:
    bl asm_blinkOnce
    b asm_blinkLoop

asm_blinkOnce:
    push {R4, LR} // save R4 in the stack and save the return address in the load register (LR)
    ldr R4, =300000 // load 300000 to R4
    bl asm_buttonPressed // go the the button pressed branch to check R0 value.
    cmp R0, #1 // if PB4 is high, R0 will be #1. Comparing #1 (from R0) with #1, ie 1-1=0. 
              // The zero flag is set to 1 => Z = 1
    beq fast

fast:
  ldr R4, =200000 // read 200000 into R4

blink:
    // Turn LED on
    ldr R0, =GPIOB
    movs R1, #3
    bl asm_setPortBit
    // Delay
    mov R0, R4
    bl asm_delay
    // Turn LED off
    ldr R0, =GPIOB
    movs R1, #3
    bl asm_clearPortBit
    // Delay
    mov R0, R4
    bl asm_delay
    pop {R4,PC}

asm_delay:
	// delay routine in assembler
	// on entry R0 contains a number
	// this function counts down to zero from this number
	// and then returns
	subs R0,R0,#1
	bne	asm_delay
	bx LR

asm_setPortBit:
// On entry: 
// R0 points at the port (structure)
// R1 contains the bit number
	push {R0-R3,LR}	
	movs R2, #1 
	lsls R2,R2,R1 
	ldr R3,[R0,#ODR] 
	orrs R3,R2 
	str R2,[R0,#ODR] 
	pop {R0-R3,PC} 

asm_clearPortBit: 
// On entry: 
// R0 points at the port (structure)
// R1 contains the bit number
	push {R0-R3,LR}	
	movs R2, #1
	lsls R2,R2,R1
	ldr R3,[R0,#ODR]
  bics R3, R2
  str R3, [R0, #ODR]
	pop {R0-R3,PC}

asm_buttonPressed: //Checks if PB4 is HIGH, returns result to R0
    ldr R0, =GPIOB
    ldr R1, [R0, #IDR] 
    movs R2, #16 
    tst R1, R2  
    beq button_pressed 
    movs R0, #0
    bx LR
button_pressed:
    movs R0, #1
    bx LR

.end //end of file