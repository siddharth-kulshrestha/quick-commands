# Quick Commands

## Project Overview

This project contains a shell script, `qq_function.sh`, which provides a quick command-line note-taking utility named `qq`. The function is designed to be sourced into your shell environment (like `.bashrc` or `.zshrc`).

Its primary purpose is to quickly jot down notes related to the commands you are running in your terminal. It captures the last command you executed and appends it along with a message to a central notes file (`~/raw_dump.md`).

## Key Features

*   **Quick Capture:**  Jot down notes without leaving the terminal.
*   **Command Context:** Automatically captures the last executed command to provide context for your notes.
*   **Editor Integration:** Opens your default terminal editor (`$EDITOR`) to write notes.
*   **Flexible Input:** Supports inline messages for shorter notes.

## Installation and Usage

1.  **Source the script:** To use the `qq` function, you need to source the `qq_function.sh` file in your shell's configuration file. For example, add this line to your `~/.bashrc` or `~/.zshrc`:

    ```bash
    source /path/to/your/quick-commands/quick_note/qq_function.sh
    ```

2.  **Reload your shell:** After editing your shell configuration, reload it for the changes to take effect:

    ```bash
    source ~/.bashrc
    # or
    source ~/.zshrc
    ```

## How to Use `qq`

*   **`qq`**: Captures the last command, opens your default editor for a message, and saves both to `~/raw_dump.md`.

*   **`qq -m "Your message"`**: Captures the last command and appends it with the provided message directly.

*   **`qq -a`**: Opens your editor to append a message without capturing the last command.

*   **`qq -am "Your message"`**: Appends only the provided message, without opening the editor or capturing the last command.

## Development

The script is written in `bash` and uses the `getopts` utility for parsing command-line options, making it POSIX-compliant. The script is self-contained and has no external dependencies beyond standard shell utilities.
