## Document source

|Name             |Description                              |
|-----------------|-----------------------------------------|
|*cpu_4004.tex.gz*|Intel 4004 CPU opcode table              |
|*cpu_4040.tex.gz*|Intel 4040 CPU opcode table              |
|*cpu_8008.tex.gz*|Intel 8008 CPU opcode table              |
|*cpu_8080.tex.gz*|Intel 8080 CPU opcode table              |
|*cpu_8085.tex.gz*|Intel 8085 CPU opcode table              |
|*cpu_z80.tex.gz* |Zilog Z80 CPU opcode table               |
|*csv2tex.py*     |Converts *../data/cpu*.csv* to LaTeX file|

PDF translation: due to the `LastPage` page numbering, it is advisable to run
`pdflatex` twice (or use `latexmk -pdf`):

```

pdflatex cpu_4004.tex && pdflatex cpu_4004.tex

```
