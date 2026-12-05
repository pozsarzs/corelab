# Contributing to CoreLAB

Thank you for your interest in contributing to CoreLAB. Please follow these
guidelines to keep the codebase and documentation consistent.

## Code of Conduct

All contributors are expected to follow the rules outlined in
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Reporting Bugs

When opening a bug report, include the following details:
- CoreLAB version or Git commit hash
- Operating system and architecture
- Steps to reproduce the issue
- Expected and actual behavior, including any error messages or logs.

## Suggesting Features

Before implementing a major change or new feature, open an issue to discuss the
design and make sure it aligns with the project architecture.

## Development Workflow

1. Fork the repository and create a new branch from the default branch for your
   changes.
2. Keep commits focused and write clear, descriptive commit messages.
3. Ensure the project builds cleanly without introducing new warnings.
4. Open a Pull Request describing what was changed and why.

## Coding Style

In addition to Pascal, the code formatting rules also apply to C++ code -
wherever applicable.

**File Header and Directives**
- Use an 80-character framed `{ ... }` header containing the project name,
  version, copyright, file name, and short description, followed by the
  EUPL 1.2 license notice.
- Place compiler directives on a single line directly below the `unit`
  declaration: `{$MODE OBJFPC} {$H+} {$MACRO ON}`.

**Naming Conventions**
- Units: lowercase with a `u` prefix (e.g., `uintelhex`).
- Constants: `UPPER_SNAKE_CASE` (e.g., `EMPTY_RAM_BYTE`).
- Types and records: `T` prefix in PascalCase (e.g., `THexRecord`).
- Exceptions: `E` prefix in PascalCase (e.g., `EIntelHexError`).
- Parameters: `A` prefix in PascalCase (e.g., `AFilename`, `ATargetArray`).
- Functions, variables, and fields: PascalCase (e.g., `BaseAddress`, `ByteCount`);
  loop variables in lowercase (`i`, `j`).
- Keywords and `string`: lowercase; other built-in types in PascalCase
  (`Byte`, `Word`, `Integer`, `Boolean`).

**Indentation and Alignment**
- Use 2 spaces for indentation.
- Align type names into columns in `var` blocks and `record` definitions.
- Align `:=` operators into columns for consecutive related assignments.

**Blocks and Control Structures**
- Place `begin` and `end` on new lines, except in `case` branches where `begin`
  stays on the same line as the label (`$00: begin`) and `end;` aligns under `begin`.
- Format `if-then-else` statements in one of three ways:
  - Short: single line (`if ... then ... else ...;`).
  - Single block: `begin` on a new line, `else` on the same line as `end`
    (`end else ...;`).
  - Two blocks: both `begin` keywords on new lines, `else` on the same line as
    the first `end` (`end else`).

**Comments**
- Use uppercase `//` header comments before functions.
- Write inline code comments with `//` starting in lowercase.
- Right-align end-of-line comments to column 80.

## Documentation Formatting Rules

- Use `#` (H1) only in the main *README.md* file; all other documentation files
  start with `##` (H2).
- Lists are always marked with '-', and parts to be written in italics are
  always marked with '*..*'.  
- Start all table headers and text descriptions with a capital letter.
- Omit trailing periods in table cells for phrases; use periods only for full
  sentences.
- Preserve the original casing of code elements, file names, and directory names.
- Write acronyms in uppercase (e.g., I/O).
- Format code and identifiers with backticks: `TMyClass`.
- Format file names and paths in italics: *..\MyDir\\*.
- Format menu names and UI elements in bold: **File/Open**, **OK**.

## License

By contributing to CoreLAB, you agree that your contributions will be licensed
under the project license defined in [LICENSE.md](LICENSE.md).
