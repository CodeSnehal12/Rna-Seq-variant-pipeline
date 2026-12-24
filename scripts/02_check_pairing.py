#!/usr/bin/env python3
"""STATUS: Reference (rewritten from the recorded pairing check).

Compare R1 and R2 read IDs position by position. With --out-prefix, also write
only the matching pairs. Original files are never modified.

Usage: python scripts/02_check_pairing.py R1.fastq.gz R2.fastq.gz \
           [--out-prefix 00_RawData/paired/SAMPLE01]
"""
import argparse
import gzip
from collections import Counter
from itertools import zip_longest
from pathlib import Path


def records(path):
    with gzip.open(path, "rt") as handle:
        while True:
            rec = [handle.readline() for _ in range(4)]
            if not rec[0]:
                return
            if not (rec[3] and rec[0].startswith("@") and rec[2].startswith("+")):
                raise ValueError(f"Broken FASTQ record in {path}")
            yield rec


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("r1")
    parser.add_argument("r2")
    parser.add_argument("--out-prefix")
    args = parser.parse_args()

    outputs = []
    if args.out_prefix:
        Path(args.out_prefix).parent.mkdir(parents=True, exist_ok=True)
        # "x" mode refuses to overwrite an existing file
        outputs = [gzip.open(f"{args.out_prefix}_{m}.fastq.gz", "xt", compresslevel=1)
                   for m in ("R1", "R2")]

    counts = Counter()
    for a, b in zip_longest(records(args.r1), records(args.r2)):
        if a is None:
            counts["extra records in R2"] += 1
        elif b is None:
            counts["extra records in R1"] += 1
        elif a[0].split()[0] == b[0].split()[0]:
            counts["matching pairs"] += 1
            for out, rec in zip(outputs, (a, b)):
                out.writelines(rec)
        else:
            counts["mismatched positions"] += 1

    for out in outputs:
        out.close()
    for key in ("matching pairs", "mismatched positions",
                "extra records in R1", "extra records in R2"):
        print(f"{key}: {counts[key]:,}")


if __name__ == "__main__":
    main()
