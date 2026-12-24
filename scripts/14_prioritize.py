#!/usr/bin/env python3
"""STATUS: Reference (new code following the recorded selection criteria).

Candidates: HIGH or MODERATE impact on a protein-coding transcript.
Shortlist: Tier 1 or 2 candidates with a loss-of-function consequence.
Usage: python scripts/14_prioritize.py <sample>
"""
import sys
from pathlib import Path

LOF = {"frameshift_variant", "stop_gained", "stop_lost", "start_lost",
       "splice_acceptor_variant", "splice_donor_variant", "exon_loss_variant"}

sample = sys.argv[1]
tiers = {}
with open(f"09_Variants/Comparison/{sample}.variant_evidence_tiers.tsv") as tsv:
    next(tsv)
    for line in tsv:
        f = line.rstrip("\n").split("\t")
        tiers[tuple(f[:4])] = int(f[-1])

candidates, shortlist = {}, {}
for caller in ("HaplotypeCaller", "VarDict", "VarScan"):
    with open(f"10_Annotation/SnpEff/output/{sample}.{caller}.annotated.vcf") as vcf:
        for line in vcf:
            if line.startswith("#"):
                continue
            f = line.rstrip("\n").split("\t")
            key = (f[0], f[1], f[3], f[4])
            info = dict(x.split("=", 1) for x in f[7].split(";") if "=" in x)
            if key[3] == "*" or "ANN" not in info:
                continue
            for ann in info["ANN"].split(","):
                a = ann.split("|")
                effects, impact, biotype = set(a[1].split("&")), a[2], a[7]
                if biotype != "protein_coding" or impact not in ("HIGH", "MODERATE"):
                    continue
                gene = (a[3], a[4])
                candidates.setdefault((key, gene), set()).update(effects)
                if tiers[key] <= 2 and effects & LOF:
                    shortlist.setdefault((key, gene), set()).update(effects & LOF)

outdir = Path("11_Prioritization/results")
outdir.mkdir(parents=True, exist_ok=True)
for name, table in (("protein_coding_candidates", candidates),
                    ("high_evidence_shortlist", shortlist)):
    with (outdir / f"{sample}.{name}.tsv").open("w") as out:
        print("chrom", "pos", "ref", "alt", "tier", "gene", "gene_id",
              "consequences", sep="\t", file=out)
        for (key, gene), effects in table.items():
            print(*key, tiers[key], *gene, ",".join(sorted(effects)), sep="\t", file=out)
    print(f"{name}: {len({k for k, _ in table}):,} variants")

with open("03_Reference/GRCh38.fa.fai") as fai, \
        (outdir / f"{sample}.high_evidence.vcf").open("w") as vcf:
    print("##fileformat=VCFv4.2", file=vcf)
    for line in fai:
        name, length = line.split("\t")[:2]
        print(f"##contig=<ID={name},length={length}>", file=vcf)
    print("#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO", file=vcf)
    for chrom, pos, ref, alt in sorted({k for k, _ in shortlist}):
        print(chrom, pos, ".", ref, alt, ".", ".", ".", sep="\t", file=vcf)
