## FREE Reverse Engineering Self-Study Course [HERE](https://github.com/mytechnotalent/Reverse-Engineering-Tutorial)
### VIDEO PROMO [HERE](https://www.youtube.com/watch?v=aD7X9sXirF8)

<br>

# RP2350 Button Driver
An RP2350 Button driver written entirely in ARM Assembler.

<br>

# Install ARM Toolchain (Windows / RP2350 Cortex-M33)
Official Raspberry Pi guidance for RP2350 ARM recommends the Arm GNU Toolchain from developer.arm.com.

## Official References
- Raspberry Pi Pico SDK quick start: [HERE](https://github.com/raspberrypi/pico-sdk#quick-start-your-own-project)
- Tool downloads (official): [HERE](https://developer.arm.com/downloads/-/arm-gnu-toolchain-downloads)

## Install (PowerShell)
```powershell
$url = "https://developer.arm.com/-/media/Files/downloads/gnu/15.2.rel1/binrel/arm-gnu-toolchain-15.2.rel1-mingw-w64-x86_64-arm-none-eabi.zip"
$zipPath = "$env:TEMP\arm-toolchain-15-x64-win.zip"
$extractPath = "$env:TEMP\arm-extract"
$dest = "$HOME\arm-toolchain-15"

Invoke-WebRequest -Uri $url -OutFile $zipPath
Expand-Archive -LiteralPath $zipPath -DestinationPath $extractPath -Force
Move-Item "$extractPath\arm-gnu-toolchain-*" $dest -Force
Get-ChildItem -Path $dest | Select-Object Name
```

## Add Toolchain To User PATH (PowerShell)
```powershell
$toolBin = "$HOME\arm-toolchain-15\bin"
$currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($currentUserPath -notlike "*$toolBin*") {
  [Environment]::SetEnvironmentVariable("Path", "$currentUserPath;$toolBin", "User")
}
```

Close and reopen your terminal after updating PATH.

## Verify Toolchain
```powershell
arm-none-eabi-as --version
arm-none-eabi-ld --version
arm-none-eabi-objcopy --version
```

## Build This Project
```powershell
.\build.bat
```
On macOS/Linux:
```bash
./build.sh
```

## Button + LED Wiring (Pico 2 Target)
- GP15 (Pin 20) → tactile button → GND (internal pull-up enabled)
- GP16 (Pin 21) → 330 ohm resistor → LED anode
- LED cathode → GND (Pin 23)

<br>

# Build
```
.\build.bat
```
On macOS/Linux:
```
./build.sh
```

<br>

# Clean
```
.\clean.bat
```

On macOS/Linux:
```
./clean.sh
```

<br>

# Flash
Windows:
```
.\flash.bat
```

macOS/Linux:
```
./flash.sh
```

Or via UF2:
1. Hold BOOTSEL button
2. Plug in USB
3. Copy project/button.uf2 to RP2350 drive

<br>

# main.s Code
```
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
```

<br>

# License
[Apache License 2.0](https://github.com/mytechnotalent/RP2350_Button_Driver/blob/main/LICENSE)
