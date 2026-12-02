# Project Task 2: Fibonacci sequence fib(1) ... fib(n) on the single-cycle CPU, using the new blt, bge and lui
# n is read from the switches (0x200), each fib(i) is shown on the LEDs (0x100) for 1 s
# a short blank between numbers makes equal numbers (1 1) show as two blinks
# n >= 25 does not fit on 16 LEDs, so all LEDs turn on instead
.text
main:
    addi x2, x0, 256  # sp = top of the data memory region
    addi x5, x0, 256  # x5 = LED address
    addi x6, x0, 512  # x6 = switch address
    lui x7, 16  # x7 = 0x10000
    addi x7, x7, -1  # x7 = 0xFFFF, all LEDs on (too big for addi alone)
    addi x29, x0, 25  # n must be less than 25
loop:
    lw x9, 0(x6)  # n = switch value
    bge x9, x29, too_big  # n >= 25, answer does not fit
    sw x0, 0(x5)  # LEDs off between rounds
    addi x12, x0, 250
    jal x1, delay  # 1 s gap before the sequence starts
    addi x8, x0, 1  # i = 1
seq:
    blt x9, x8, loop  # i > n, sequence done, start again
    addi x10, x8, 0
    jal x1, fib  # x10 = fib(i)
    sw x10, 0(x5)  # show fib(i) on the LEDs
    addi x12, x0, 250
    jal x1, delay  # keep it on for 1 s
    sw x0, 0(x5)  # short blank between numbers
    addi x12, x0, 50
    jal x1, delay  # 0.2 s
    addi x8, x8, 1  # i + 1
    jal x0, seq
too_big:
    sw x7, 0(x5)  # all LEDs on
    jal x0, loop
fib:
    # fib(n) = n for n < 2, else fib(n - 1) + fib(n - 2)
    addi x28, x0, 2
    blt x10, x28, fib_ret  # n < 2, return n
    addi x2, x2, -8  # store in stack, 2 words per call
    sw x1, 4(x2)  # save return address, non-leaf
    sw x10, 0(x2)  # save n
    addi x10, x10, -1
    jal x1, fib  # x10 = fib(n - 1)
    lw x11, 0(x2)  # x11 = n
    sw x10, 0(x2)  # reuse the slot to keep fib(n - 1)
    addi x10, x11, -2
    jal x1, fib  # x10 = fib(n - 2)
    lw x11, 0(x2)  # x11 = fib(n - 1)
    add x10, x10, x11  # fib(n) = fib(n - 2) + fib(n - 1)
    lw x1, 4(x2)  # restore return address
    addi x2, x2, 8  # deallocate stack memory
fib_ret:
    jalr x0, 0(x1)  # return
delay:
    # x12 x 2000 x 2 cycles, so x12 = 250 gives 1,000,000 cycles = 1 s at 1 MHz
    addi x31, x0, 2000
delay_inner:
    addi x31, x31, -1
    bne x31, x0, delay_inner
    addi x12, x12, -1
    bne x12, x0, delay
    jalr x0, 0(x1)  # return, leaf so no stack needed
