#!/usr/bin/env python3
# +----------------------------------------------------------------------------+
# | CoreLAB - Modular Processor Simulation Framework                           |
# | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                       |
# | csv2md                                                                     |
# | .csv to .md converter                                                      |
# +----------------------------------------------------------------------------+

import argparse
import csv
import gzip
from pathlib import Path


def csv_to_md(path: Path, keep_empty: bool = False) -> str:
    opener = gzip.open if path.suffix == '.gz' else open
    rows = []
    with opener(path, 'rt', encoding='utf-8') as f:
        reader = csv.reader(f, delimiter=';')
        next(reader, None)  # fejléc átugrása
        for r in reader:
            if len(r) < 5:
                continue
            opcode, mnem, size, cycles, flags = (c.strip() for c in r[:5])
            if not keep_empty and not mnem:
                continue
            rows.append((opcode, mnem, size, cycles, flags))

    headers = ('Opcode', 'Mnemonic', 'Size', 'Cycles', 'Flag')
    widths = [
        max(len(h), *(len(r[i]) for r in rows)) if rows else len(h)
        for i, h in enumerate(headers)
    ]

    lines = [
        f"|{headers[0]:^{widths[0]}}|{headers[1]:<{widths[1]}}|{headers[2]:>{widths[2]}}|{headers[3]:>{widths[3]}}|{headers[4]:<{widths[4]}}|",
        f"|:{'-' * (widths[0] - 2)}:|:{'-' * (widths[1] - 1)}|{'-' * (widths[2] - 1)}:|{'-' * (widths[3] - 1)}:|{'-' * widths[4]}|",
    ]
    for op, mn, sz, cy, fl in rows:
        lines.append(
            f"|{op:^{widths[0]}}|{mn:<{widths[1]}}|{sz:>{widths[2]}}|{cy:>{widths[3]}}|{fl:<{widths[4]}}|"
        )
    return '\n'.join(lines) + '\n'


def main():
    p = argparse.ArgumentParser(description='CoreLAB CPU CSV -> Markdown table')
    p.add_argument('files', nargs='+', help='Bemeneti .csv vagy .csv.gz fájl(ok)')
    p.add_argument('-o', '--outdir', help='Kimeneti könyvtár (fájlonként külön .md)')
    p.add_argument('--keep-empty', action='store_true', help='Üres opkód-sorok megtartása')
    args = p.parse_args()

    for f in args.files:
        src = Path(f)
        md = csv_to_md(src, keep_empty=args.keep_empty)
        if args.outdir:
            out_dir = Path(args.outdir)
            out_dir.mkdir(parents=True, exist_ok=True)
            stem = src.name.removesuffix('.gz').removesuffix('.csv')
            (out_dir / f'{stem}.md').write_text(md, encoding='utf-8', newline='\n')
        else:
            print(md, end='')


if __name__ == '__main__':
    main()
