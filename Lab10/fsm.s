
# Lab 10: Lab 5 countdown FSM in assembly
# Memory map from Lab 8: LEDs 0x100, switches 0x200, reset button 0x300 (free selector 11)

.text
main:
    addi x2, x0, 256  # sp = top of the data memory region
    addi x5, x0, 256  # x5 = LED address
    addi x6, x0, 512  # x6 = switch address
    addi x7, x0, 768  # x7 = reset button address

wait:
    # input waiting state
    sw x0, 0(x5)  # LEDs off
    lw x10, 0(x7)  # read reset button
    bne x10, x0, wait  # stay here while reset is held
    lw x10, 0(x6)  # x10 = switch value
    beq x10, x0, wait  # stay here while switches are 0
    jal x1, countdown  # countdown state, x10 = start value
    jal x0, wait  # back to input waiting

countdown:
    addi x2, x2, -8  # store in stack
    sw x1, 4(x2)  # save return address, non-leaf
    sw x8, 0(x2)  # save x8, callee-saved register
    addi x8, x10, 0  # x8 = counter, switches are not read again

count_loop:
    sw x8, 0(x5)  # show counter on LEDs
    beq x8, x0, count_done  # reached 0, go back to waiting
    jal x1, delay  # wait 1 s, x10 = 1 if reset was pressed
    bne x10, x0, count_reset
    addi x8, x8, -1  # counter - 1
    jal x0, count_loop

count_reset:
    addi x8, x0, 0  # clear counter
    sw x0, 0(x5)  # clear LEDs

count_done:
    lw x8, 0(x2)  # restore x8
    lw x1, 4(x2)  # restore return address
    addi x2, x2, 8  # deallocate stack memory
    jalr x0, 0(x1)  # return

delay:
    # 1250 x 2000 x 4 cycles = 10,000,000 cycles = 1 s at 10 MHz
    # at 1 MHz (course project) use 125 instead of 1250
    addi x28, x0, 1250  # outer loop count

delay_outer:
    addi x29, x0, 2000  # inner loop count

delay_inner:
    lw x10, 0(x7)  # read reset button
    bne x10, x0, delay_end  # pressed, leave right away
    addi x29, x29, -1
    bne x29, x0, delay_inner
    addi x28, x28, -1
    bne x28, x0, delay_outer

delay_end:
    jalr x0, 0(x1)  # return, x10 = button value
