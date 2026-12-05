<div align="center">

# ⚗️ Chemical Formula Parser

### Lexical Analyzer & Context-Free Grammar Parser Built with Flex, Yacc & C++

[![C++](https://img.shields.io/badge/C%2B%2B-Compiler_Frontend-00599C?style=for-the-badge&logo=cplusplus&logoColor=white)](main.cpp)
[![Flex](https://img.shields.io/badge/Lexer-Flex-444444?style=for-the-badge)](formula.l)
[![Yacc](https://img.shields.io/badge/Parser-Yacc_%2F_Bison-444444?style=for-the-badge)](formula.y)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

<p align="center">
  An interactive CLI parser that tokenizes chemical formulas using <b>Flex</b>, validates nested parenthesized stoichiometry via a <b>Yacc</b> context-free grammar, computes molecular weights from an atomic table, and highlights matched grammar rules in ANSI color.
</p>

</div>

---

## ✨ Features

- **Lexical Analysis (`formula.l`)**: Recognizes element symbols, numeric subscripts, and grouping parentheses (with case-normalization support).
- **Grammar Parsing (`formula.y`)**: Validates nested chemical groups such as `(CH3)2OH` and accumulates element counts recursively.
- **Molecular Weight Calculation (`atom_table.cpp`)**: Resolves atomic masses across standard periodic table elements.
- **Interactive ANSI Terminal UI (`main.cpp`)**: Color-coded token stream, matched grammar rule trace, and total molar mass output.

---

## 🚀 Build & Run

### Prerequisites
- `g++` / `gcc`
- `flex`
- `yacc` or `bison -y`
- `make`

### Compile & Execute
```bash
make
./chem_parser
```

### Example Formulas to Try
- `H2O`
- `c6h12o6`
- `NaCl`
- `(CH3)2OH`

Clean generated build artifacts:
```bash
make clean
```

---

## 📝 License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.
