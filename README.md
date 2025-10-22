# Banglish Programming Language

Banglish is a tiny interpreted language inspired by Python but designed with Banglish (Bangla + English) keywords. It is implemented using Flex and Bison so that you can experiment with building interpreters on an Arch Linux machine.

## Language overview

* `likho <expression>` – print the value of an expression. Statements are newline-terminated, so press **Enter** after each command or make sure your script files end each statement with a newline.
* Assignments use the `=` operator just like Python: `nam = 42`.
* Numeric expressions support `+`, `-`, `*`, `/`, unary minus, and parentheses.
* String literals are wrapped in double quotes and support the escapes `\n`, `\t`, `\r`, `\"`, and `\\`.
* Adding two strings concatenates them. Arithmetic operators with mismatched types print a helpful error.
* Variables are dynamically typed and persist between statements inside the same program.

Example script (`examples/hello.bgl`):

```text
nam = "Bangla"
bochor = 2024
likho nam + " coding"  # prints: Bangla coding
likho bochor + 1        # prints: 2025
```

## Project layout

```
./banglish_lang/
├── Makefile        # Build instructions for Flex/Bison/GCC
├── banglish.l      # Lexer definition (Flex)
├── banglish.y      # Parser and evaluator (Bison)
├── main.c          # Entry point for the interpreter / REPL
└── value.h         # Shared value structure definition
```

## Building on Arch Linux

1. Install the required toolchain once:

   ```bash
   sudo pacman -S --needed flex bison gcc make
   ```

2. Build the interpreter:

   ```bash
   cd banglish_lang
   make
   ```

   The build produces a binary named `banglish`.

## Running Banglish programs

* **Interactive shell** – start the REPL and type commands directly:

  ```bash
  ./banglish
  ```

* **Execute a script file** – pass a `.bgl` file path as the first argument:

  ```bash
  ./banglish path/to/script.bgl
  ```

  Use `Ctrl+D` to exit the interactive shell when running from a terminal.

## Extending the language

* Add new keywords by editing the lexer rules in `banglish_lang/banglish.l` and updating the grammar in `banglish_lang/banglish.y`.
* Use the helper functions in the parser (`add_values`, `print_value`, etc.) as a template for supporting new data types or control-flow statements.
* Run `make clean` to remove generated files before rebuilding if you touch the grammar or lexer.

## Troubleshooting

* **`undefined variable` errors** – ensure you assign to a name before using it. The interpreter reports the input line number for easier debugging.
* **`division by zero`** – guarded at runtime; the interpreter warns and returns `0.0` for the expression.
* **Flex/Bison not found** – confirm the `pacman` command above succeeded and that `/usr/bin` is in your `PATH`.

Happy hacking! Lekho Banglish-e, bhaia/bon! 🇧🇩
