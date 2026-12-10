

import math
# ======== Color Palette ========
RESET = "\033[0m"
RED = "\033[38;5;160m"          # main deep crimson red
BRIGHT_RED = "\033[38;5;196m"   # highlight bright red
WHITE = "\033[38;5;255m"        # white for shapes
BOLD = "\033[1m"
DIM = "\033[2m"

STAR = f"{WHITE}* {RESET}"
SPACE = "  "

# ======== Menu Text ========
MENU_TEXT = (
    f"\n{RED}{BOLD}╔════════════════════════════════════════════════════╗{RESET}\n"
    f"{BRIGHT_RED}{BOLD}               SHAPE GENERATION SYSTEM{RESET}\n"
    f"{RED}{BOLD}╚════════════════════════════════════════════════════╝{RESET}\n"
    f"{RED}1.{RESET} Rectangle\n"
    f"{RED}2.{RESET} Square\n"
    f"{RED}3.{RESET} Triangle\n"
    f"{RED}4.{RESET} Circle\n"
    f"{RED}5.{RESET} Exit\n"
    f"{DIM}{RED}──────────────────────────────────────────────────────{RESET}\n"
    f"{BRIGHT_RED}{BOLD}Select a shape (1–5): {RESET}"
)

RECT_W_PROMPT = f"{BRIGHT_RED}Enter rectangle width (1–9): {RESET}"
RECT_H_PROMPT = f"{BRIGHT_RED}Enter rectangle height (1–9): {RESET}"
SQUARE_PROMPT = f"{BRIGHT_RED}Enter square size (1–9): {RESET}"
TRI_PROMPT = f"{BRIGHT_RED}Enter triangle height (1–9): {RESET}"
CIRCLE_PROMPT = f"{BRIGHT_RED}Enter circle radius (1–9): {RESET}"

INVALID_MSG = f"{DIM}{RED}Invalid input. Please try again.{RESET}\n"

# ======== Input Helpers ========
def read_single_menu_choice() -> str:
    s = input(MENU_TEXT)
    if len(s) != 1 or s not in "12345":
        print(INVALID_MSG)
        return ""
    return s

def read_single_digit(prompt: str) -> int:
    s = input(prompt)
    if len(s) != 1 or s < '1' or s > '9':
        print(INVALID_MSG)
        return 0
    return int(s)

# ======== Drawing Routines ========
def draw_rectangle_py(width: int, height: int):
    print(f"\n{RED}{BOLD}Rectangle Shape{RESET}\n")
    for _ in range(height):
        print(STAR * width)
    print(f"\n{BRIGHT_RED}Rectangle complete.{RESET}\n")

def draw_square_py(size: int):
    print(f"\n{RED}{BOLD}Square Shape{RESET}\n")
    for _ in range(size):
        print(STAR * size)
    print(f"\n{BRIGHT_RED}Square complete.{RESET}\n")

def draw_triangle_py(height: int):
    print(f"\n{RED}{BOLD}Triangle Shape{RESET}\n")
    for i in range(1, height + 1):
        print(STAR * i)
    print(f"\n{BRIGHT_RED}Triangle complete.{RESET}\n")

def draw_circle_py(radius: int):
    print(f"\n{RED}{BOLD}Circle Shape{RESET}\n")
    d = 2 * radius + 1
    for y in range(d):
        row = []
        for x in range(d):
            dx, dy = y - radius, x - radius
            row.append(STAR if dx*dx + dy*dy <= radius*radius else SPACE)
        print("".join(row))
    print(f"\n{BRIGHT_RED}Circle complete.{RESET}\n")

# ======== Intro / Outro ========
def intro_message():
    print(f"{RED}{BOLD}Shape Generation System Ready{RESET}")
    print(f"{DIM}{BRIGHT_RED}Welcome, Architect.{RESET}\n")

def exit_message():
    print(f"\n{RED}{BOLD}System shutting down...{RESET}")
    print(f"{DIM}{BRIGHT_RED}Goodbye, Architect.{RESET}\n")

# ======== Main Loop ========
def main():
    intro_message()
    while True:
        choice = read_single_menu_choice()
        if not choice:
            continue

        if choice == '1':
            w = read_single_digit(RECT_W_PROMPT)
            if not w: continue
            h = read_single_digit(RECT_H_PROMPT)
            if not h: continue
            draw_rectangle_py(w, h)

        elif choice == '2':
            sz = read_single_digit(SQUARE_PROMPT)
            if not sz: continue
            draw_square_py(sz)

        elif choice == '3':
            th = read_single_digit(TRI_PROMPT)
            if not th: continue
            draw_triangle_py(th)

        elif choice == '4':
            r = read_single_digit(CIRCLE_PROMPT)
            if not r: continue
            draw_circle_py(r)

        elif choice == '5':
            exit_message()
            break

if __name__ == "__main__":
    main()
