# Shape Generation System — x86 NASM Assembly & Python
---
## Overview

The **Shape Generation System** provides an interactive menu loop where users select a geometric primitive, specify bounded single-digit dimensions (`1–9`), and render proportional ASCII shapes in real time. Building identical functionality across two opposite ends of the abstraction spectrum highlights how CPU registers, system calls, and memory buffers operate under the hood compared to modern interpreted languages.

---

## Supported Shapes & Rendering Logic

Both programs enforce proportional visual spacing using `"* "` (2 bytes) for filled cells and `"  "` (2 spaces) for empty cells so that shapes do not appear vertically stretched in standard monospace terminals.

| Option | Shape | Parameters (`1–9`) | Rendering Algorithm |
| :---: | :--- | :--- | :--- |
| **1** | **Rectangle** | `width`, `height` | Nested loops iterating `height` rows by `width` columns, printing `"* "` per cell. |
| **2** | **Square** | `size` | Symmetric nested loops iterating `size × size` cells. |
| **3** | **Triangle** | `height` | Right-angled incremental triangle printing $i$ stars on row $i$ for $1 \le i \le \text{height}$. |
| **4** | **Circle** | `radius` ($r$) | Evaluates a $(2r + 1) \times (2r + 1)$ coordinate grid centered at $(r, r)$. For each cell $(x, y)$, computes squared Euclidean distance $dx^2 + dy^2 = (y - r)^2 + (x - r)^2$ and plots `"* "` if $dx^2 + dy^2 \le r^2$, otherwise `"  "`. |
| **5** | **Exit** | — | Cleanly terminates the program loop and exits with status code `0`. |

---

## Sample Console Output

```text
╔════════════════════════════════════════════════════╗
               SHAPE GENERATION SYSTEM
╚════════════════════════════════════════════════════╝
1. Rectangle
2. Square
3. Triangle
4. Circle
5. Exit
──────────────────────────────────────────────────────
Select a shape (1–5): 4
Enter circle radius (1–9): 3

      *       
  * * * * *   
  * * * * *   
* * * * * * * 
  * * * * *   
  * * * * *   
      *       

```

---

## Architecture & Low-Level Implementation (`shapes.asm`)

The Assembly version targets the **32-bit x86 Linux ABI** and is structured into three distinct memory sections:

### 1. Memory Layout (`.data` & `.bss`)

* **`.data` (Initialized Read-Only/Static Strings):** Stores menu text, parameter prompts, error messages, newline bytes (`0x0A`), and 2-byte visual tokens (`star db "* ",0` and `space db "  ",0`). String lengths are calculated at assembly time using `equ $-label`.
* **`.bss` (Uninitialized Byte Buffers):** Allocates minimal static storage (`choice` and `input` at 2 bytes each; `rect_w`, `rect_h`, `sq_size`, `tri_height`, `radius`, and `diameter` at 1 byte each)—requiring **less than 15 bytes** of writable variable memory.

### 2. Direct Linux Kernel System Calls (`int 0x80`)

All I/O bypasses C standard libraries (`libc`) and invokes Linux kernel syscalls directly via interrupt `0x80`:

* **`sys_write` (`eax = 4`):** Writes prompts, star tokens, and newlines to `stdout` (`ebx = 1`).
* **`sys_read` (`eax = 3`):** Reads exactly 2 bytes (`character + '\n'`) from `stdin` (`ebx = 0`).
* **`sys_exit` (`eax = 1`):** Exits cleanly with return code `0` (`xor ebx, ebx`).

### 3. Input Validation & Buffer Flushing (`flush_input`)

A common pitfall in raw `sys_read` console programs is leftover characters remaining in the OS `stdin` buffer when a user types multi-character strings (e.g., `"12"` or `"abc"`).

* Every read checks `cmp byte [input+1], 10` to verify that the second byte is strictly an ASCII newline (`\n`).
* If extra characters exist, execution jumps to `flush_input`, which loops 1-byte `sys_read` calls until it consumes the trailing `\n` or `EOF`, then prints an error and returns cleanly to the main menu without corrupting subsequent prompts.
* Numeric inputs are bounds-checked against ASCII `'1'` (`0x31`) and `'9'` (`0x39`) before converting to raw integers via `sub al, '0'`.

### 4. Register & Stack Discipline

* **Nested Loops (`draw_rectangle`, `draw_square`):** Uses `ecx` with the x86 `loop` instruction for inner column iteration, saving and restoring the outer row counter on the hardware stack (`push ecx` / `pop ecx`) since `sys_write` clobbers `ecx` with the buffer pointer.
* **Coordinate Arithmetic (`draw_circle`):** Uses `esi` (row index), `edi` (column index), `ebx` (radius), and signed integer multiplication (`imul`) to compute $(row - r)^2 + (col - r)^2$ entirely in CPU registers without floating-point overhead.

---

## High-Level Implementation (`ics.py`)

The Python implementation mirrors the exact control flow and mathematical logic of `shapes.asm` while leveraging high-level abstractions:

* **Modular Input Helpers:** `read_single_menu_choice()` and `read_single_digit()` replicate the strict single-character validation and bounds checking (`1–9`) using Python string slicing and length checks.
* **Enhanced Terminal UI:** Uses ANSI 256-color escape sequences (`\033[38;5;...m`) and Unicode box-drawing characters for visual hierarchy.
* **Concise Grid Rendering:** Replaces manual register tracking and stack pushes with `range()` loops, string multiplication (`STAR * width`), and list comprehensions.
