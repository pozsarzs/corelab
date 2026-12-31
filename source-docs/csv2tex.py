#!/usr/bin/env python3
# +----------------------------------------------------------------------------+
# | CoreLAB v0.2 - Modular Processor Simulation Framework                      |
# | Copyright (C) 2026-2027 Pozsar Zsolt <pozsarzs@gmail.com>                  |
# | csv2tex                                                                    |
# | Convert CoreLAB cpu_*.csv(.gz) files to standalone LaTeX tables.           |
# +----------------------------------------------------------------------------+

import argparse
import csv
import gzip
from pathlib import Path

CPU_TITLES = {
    '4004': 'Intel 4004 CPU',
    '4040': 'Intel 4040 CPU',
    '8008': 'Intel 8008 CPU',
    '8080': 'Intel 8080 CPU',
    '8085': 'Intel 8085 CPU',
    'z80':  'Zilog Z80 CPU',
}

LATEX_SPECIAL = {
    '\\': r'\textbackslash{}',
    '{':  r'\{',
    '}':  r'\}',
    '$':  r'\$',
    '&':  r'\&',
    '#':  r'\#',
    '%':  r'\%',
    '_':  r'\_',
    '^':  r'\textasciicircum{}',
    '~':  r'\textasciitilde{}',
    '|':  r'\textbar{}',
}

def escape_latex(text: str) -> str:
    return ''.join(LATEX_SPECIAL.get(ch, ch) for ch in text)

def infer_title(path: Path) -> str:
    stem = path.name
    for suffix in ('.gz', '.csv'):
        if stem.endswith(suffix):
            stem = stem[:-len(suffix)]
    key = stem.removeprefix('cpu_').lower()
    if key in CPU_TITLES:
        return CPU_TITLES[key]
    return f"{key.upper()} CPU"

def csv_to_tex(
    path: Path,
    title: str | None = None,
    skip_empty: bool = False,
    font_size: str = 'footnotesize',
) -> str:
    opener = gzip.open if path.suffix == '.gz' else open
    rows = []
    with opener(path, 'rt', encoding='utf-8') as f:
        reader = csv.reader(f, delimiter=';')
        next(reader, None)  # skip CSV header
        for r in reader:
            if not r:
                continue
            cols = [c.strip() for c in (r + [''] * 6)[:6]]
            if skip_empty and not cols[1]:
                continue
            rows.append(cols)

    doc_title = title or infer_title(path)
    esc_title = escape_latex(doc_title)

    # Calculate Description column width so the table fits neatly on A4
    max_op = max((len(r[0]) for r in rows), default=6)
    max_mn = max((len(r[1]) for r in rows), default=8)
    max_fl = max((len(r[4]) for r in rows), default=5)
    # Use a wider description column for compact CPUs (e.g. 4004), narrower for Z80
    desc_width_mm = 70 if (max_op > 4 or max_mn > 14 or max_fl > 6) else 88

    lines = [
        r'\documentclass[a4paper,10pt]{article}',
        r'\usepackage[utf8]{inputenc}',
        r'\usepackage[T1]{fontenc}',
        r'\usepackage{lmodern}',
        r'\usepackage[scaled=0.88]{DejaVuSansMono}',
        r'\usepackage[a4paper,left=18mm,right=14mm,top=18mm,bottom=14mm,headheight=15pt,headsep=4mm]{geometry}',
        r'\usepackage{array}',
        r'\usepackage{longtable}',
        r'\usepackage{fancyhdr}',
        r'\usepackage{lastpage}',
        r'',
        r'% Header: CPU title on left, page/total on right (matching Calc export)',
        r'\pagestyle{fancy}',
        r'\fancyhf{}',
        rf'\fancyhead[L]{{\sffamily\bfseries\large {esc_title}}}',
        r'\fancyhead[R]{\sffamily\normalsize \thepage/\pageref{LastPage}}',
        r'\renewcommand{\headrulewidth}{0pt}',
        r'\renewcommand{\footrulewidth}{0pt}',
        r'',
        r'\setlength{\LTpre}{0pt}',
        r'\setlength{\LTpost}{0pt}',
        r'\setlength{\tabcolsep}{4pt}',
        r'\renewcommand{\arraystretch}{1.08}',
        r'',
        r'\begin{document}',
        rf'\{font_size}\ttfamily',
        rf'\begin{{longtable}}{{|c|l|r|r|c|>{{\raggedright\arraybackslash}}p{{{desc_width_mm}mm}}|}}',
        r'\hline',
        r'\multicolumn{1}{|c|}{\textbf{Opcode}} & '
        r'\multicolumn{1}{c|}{\textbf{Mnemonic}} & '
        r'\multicolumn{1}{c|}{\textbf{Size}} & '
        r'\multicolumn{1}{c|}{\textbf{Cycles}} & '
        r'\multicolumn{1}{c|}{\textbf{Flags}} & '
        r'\multicolumn{1}{c|}{\textbf{Description}} \\',
        r'\hline',
        r'\endfirsthead',
        r'\hline',
        r'\multicolumn{1}{|c|}{\textbf{Opcode}} & '
        r'\multicolumn{1}{c|}{\textbf{Mnemonic}} & '
        r'\multicolumn{1}{c|}{\textbf{Size}} & '
        r'\multicolumn{1}{c|}{\textbf{Cycles}} & '
        r'\multicolumn{1}{c|}{\textbf{Flags}} & '
        r'\multicolumn{1}{c|}{\textbf{Description}} \\',
        r'\hline',
        r'\endhead',
        r'\hline',
        r'\endfoot',
        r'\hline',
        r'\endlastfoot',
    ]

    for op, mn, sz, cy, fl, desc in rows:
        row_str = ' & '.join(escape_latex(c) for c in (op, mn, sz, cy, fl, desc))
        lines.append(rf'{row_str} \\')

    lines.extend([
        r'\end{longtable}',
        r'\end{document}',
        '',
    ])
    return '\n'.join(lines)

def main():
    p = argparse.ArgumentParser(description='CoreLAB CPU CSV -> LaTeX (.tex) converter')
    p.add_argument('files', nargs='+', help='Bemeneti .csv vagy .csv.gz fájl(ok)')
    p.add_argument('-o', '--outdir', help='Kimeneti könyvtár (fájlonként külön .tex)')
    p.add_argument('-t', '--title', help='Egyedi fejléc-cím (pl. "Intel 4004 CPU")')
    p.add_argument('--skip-empty', action='store_true', help='Üres opkód-sorok kihagyása')
    p.add_argument(
        '--font-size',
        default='footnotesize',
        choices=['tiny', 'scriptsize', 'footnotesize', 'small', 'normalsize'],
        help='Táblázat betűmérete (alapértelmezett: footnotesize)',
    )
    args = p.parse_args()

    for f in args.files:
        src = Path(f)
        tex = csv_to_tex(
            src,
            title=args.title,
            skip_empty=args.skip_empty,
            font_size=args.font_size,
        )
        if args.outdir:
            out_dir = Path(args.outdir)
            out_dir.mkdir(parents=True, exist_ok=True)
            stem = src.name
            for suffix in ('.gz', '.csv'):
                if stem.endswith(suffix):
                    stem = stem[:-len(suffix)]
            (out_dir / f'{stem}.tex').write_text(tex, encoding='utf-8', newline='\n')
        else:
            print(tex, end='')

if __name__ == '__main__':
    main()
