#!/usr/bin/env python3
"""STATUS: Reference (new code following the recorded tier definitions).

A caller "passes" a variant when its VCF FILTER column is PASS.
Usage: python scripts/12_integrate_tiers.py <sample>
"""
import gzip
import sys
from pathlib import Path

CALLERS = ["HaplotypeCaller", "VarDict", "VarScan"]
TIER = {3: 1, 2: 2, 1: 3, 0: 4}

sample = sys.argv[1]
calls = {}
for caller in CALLERS:
    with gzip.open(f"09_Variants/Normalized/{sample}.{caller}.norm.vcf.gz", "rt") as vcf:
        for line in vcf:
            if line.startswith("#"):
                continue
            f = line.rstrip("\n").split("\t")
            row = calls.setdefault((f[0], f[1], f[3], f[4]), {})
            if row.get(caller) != "PASS":
                row[caller] = "PASS" if f[6] == "PASS" else "FAIL"

out = Path(f"09_Variants/Comparison/{sample}.variant_evidence_tiers.tsv")
out.parent.mkdir(parents=True, exist_ok=True)
with out.open("w") as tsv:
    print("chrom", "pos", "ref", "alt", *CALLERS, "tier", sep="\t", file=tsv)
    for key, row in calls.items():
        passed = sum(v == "PASS" for v in row.values())
        print(*key, *(row.get(c, "") for c in CALLERS), TIER[passed], sep="\t", file=tsv)
print(f"{len(calls):,} unique variants written to {out}")
