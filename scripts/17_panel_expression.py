#!/usr/bin/env python3
"""STATUS: Reference (new code).

Add gene-panel membership and raw gene counts to the variant tables.
The panel file is a TSV with a header and gene symbols in the first column.
Usage: python scripts/17_panel_expression.py <sample> <panel.tsv>
"""
import sys

sample, panel_file = sys.argv[1:3]
with open(panel_file) as fh:
    next(fh)
    panel = {line.split("\t")[0].strip() for line in fh if line.strip()}

counts = {}
with open(f"14_Expression/{sample}_gene_counts.tsv") as fh:
    for line in fh:
        if not line.startswith(("#", "Geneid")):
            f = line.rstrip("\n").split("\t")
            counts[f[0]] = f[-1]

for name in ("protein_coding_candidates", "high_evidence_shortlist"):
    base = f"11_Prioritization/results/{sample}.{name}"
    with open(f"{base}.tsv") as src, open(f"{base}.panel_expression.tsv", "w") as out:
        print(next(src).rstrip("\n"), "in_panel", "raw_count", sep="\t", file=out)
        for line in src:
            f = line.rstrip("\n").split("\t")
            print(*f, "yes" if f[5] in panel else "no", counts.get(f[6], "NA"),
                  sep="\t", file=out)
