/**
 * FILE: button.s
 *
 * DESCRIPTION:
 * RP2350 Button Driver Functions. Provides button initialization and
 * reading functions for GPIO15. Configures the button pin as an input
 * with the pull-up resistor enabled.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 28, 2025
 * UPDATE DATE: December 4, 2026
 */

.syntax unified                                       // use unified assembly syntax
.cpu cortex-m33                                       // target Cortex-M33 core
.thumb                                                // use Thumb instruction set

.include "constants.s"

/**
 * Initialize the .text section.
 * The .text section contains executable code.
 */
.section .text                                        // code section
.align 2                                              // align to 4-byte boundary

/**
 * @brief   Initializes the button on GPIO15.
 *
 * @details Configures GPIO15 as an input with the pull-up resistor
 *          enabled. The button is active-low (pressed = 0, released = 1).
 *
 * @param   None
 * @retval  None
 */
.type Button_Init, %function
.global Button_Init
Button_Init:
.Button_Init_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Button_Init_Set_Pad:
  ldr   r4, =PADS_BANK0_BASE                          // load PADS_BANK0 base address
  ldr   r5, =PADS_BANK0_GPIO15_OFFSET                 // load GPIO15 pad offset
  add   r4, r4, r5                                    // add the pad register offset
  ldr   r5, [r4]                                      // load value inside pad register
  bic   r5, #(1<<7)                                   // clear the OD bit
  orr   r5, #(1<<6)                                   // set the IE bit
  orr   r5, #(1<<3)                                   // set the PUE bit
  bic   r5, #(1<<2)                                   // clear the PDE bit
  bic   r5, #(1<<8)                                   // clear the ISO bit
  str   r5, [r4]                                      // store value into pad register
.Button_Init_Set_CTRL:
  ldr   r4, =IO_BANK0_BASE                            // load IO_BANK0 base address
  ldr   r5, =IO_BANK0_GPIO15_CTRL_OFFSET              // load GPIO15 control offset
  add   r4, r4, r5                                    // add the control register offset
  ldr   r5, [r4]                                      // load value inside control register
  bic   r5, #0x1F                                     // clear the FUNCSEL field
  orr   r5, #0x05                                     // set FUNCSEL to SIO
  str   r5, [r4]                                      // store value into control register
.Button_Init_Disable_OE:
  mov   r4, #0                                        // load output disable value
  mov   r5, #15                                       // GPIO15
  mcrr  p0, #4, r5, r4, c4                            // gpioc_bit_oe_put(GPIO15, 0)
.Button_Init_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Reads the button state.
 *
 * @details Reads the current state of the button on GPIO15 through
 *          coprocessor 0. Returns 0 if the button is pressed and 1 if
 *          it is released.
 *
 * @param   None
 * @retval  r0  button state (0 = pressed, 1 = released)
 */
.type Button_Read, %function
.global Button_Read
Button_Read:
.Button_Read_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Button_Read_Execute:
  mrc   p0, #0, r4, c0, c8                            // gpioc_lo_in_get()
  lsr   r4, r4, #15                                   // shift the GPIO15 state to bit 0
  and   r0, r4, #1                                    // mask the button state bit
.Button_Read_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Checks if the button is pressed.
 *
 * @details Returns 1 if the button is currently pressed, 0 otherwise.
 *
 * @param   None
 * @retval  r0  1 if pressed, 0 if not pressed
 */
.type Button_IsPressed, %function
.global Button_IsPressed
Button_IsPressed:
.Button_IsPressed_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Button_IsPressed_Read:
  bl    Button_Read                                   // call function
  eor   r0, r0, #1                                    // invert the button state
.Button_IsPressed_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
