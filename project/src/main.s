/**
 * FILE: main.s
 *
 * DESCRIPTION:
 * RP2350 Button Driver Main Application. Main application entry point
 * for the RP2350 button driver. Monitors the button on GPIO15 and
 * controls the LED on GPIO16 based on the button state.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 2, 2025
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
 * @brief  Entry point for initialization and setup of specific functions.
 *
 *         This function is the entry point for initializing and setting up
 *         specific functions. It configures GPIO16 as an output, initializes
 *         the button on GPIO15 and then enters a loop for further execution.
 *
 * @param  None
 * @retval None
 */
.type main, %function
.global main
main:
.GPIO16_Config:
  ldr   r0, =PADS_BANK0_GPIO16_OFFSET                 // load GPIO16 pad offset
  ldr   r1, =IO_BANK0_GPIO16_CTRL_OFFSET              // load GPIO16 control offset
  mov   r2, #16                                       // GPIO16
  bl    GPIO_Config                                   // call function
.Button_Init:
  bl    Button_Init                                   // call function
.Loop:
  bl    Loop                                          // call function

/**
 * @brief   Infinite loop function.
 *
 * @details This function implements an infinite loop that reads the button
 *          on GPIO15 and drives GPIO16 high while the button is pressed,
 *          with a 10 ms debounce delay between each read.
 *
 * @param   None
 * @retval  None
 */
.type Loop, %function
.global Loop
Loop:
.Loop_Read_Button:
  bl    Button_Read                                   // call function
  cmp   r0, #0                                        // compare with 0 (pressed)
  beq   .Loop_Button_Pressed                          // branch if button pressed
.Loop_Button_Released:
  mov   r0, #16                                       // GPIO16
  bl    GPIO_Clear                                    // call function
  b     .Loop_Debounce                                // branch to debounce delay
.Loop_Button_Pressed:
  mov   r0, #16                                       // GPIO16
  bl    GPIO_Set                                      // call function
.Loop_Debounce:
  mov   r0, #10                                       // load 10 ms debounce delay into r0
  bl    Delay_MS                                      // call function
  b     Loop                                          // branch to read button again forever

/**
 * Test data and constants.
 * The .rodata section is used for constants and static data.
 */
.section .rodata                                      // read-only data section

/**
 * Initialized global data.
 * The .data section is used for initialized global or static variables.
 */
.section .data                                        // data section

/**
 * Uninitialized global data.
 * The .bss section is used for uninitialized global or static variables.
 */
.section .bss                                         // BSS section
