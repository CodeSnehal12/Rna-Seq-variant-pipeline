#!/usr/bin/env bash
# STATUS: Reference. Strandedness is not recorded: run infer_experiment.py first.
# Usage: STRAND=0|1|2 bash scripts/16_gene_counts.sh <sample>
set -euo pipefail
S=${1:?sample name}
STRAND=${STRAND:?set STRAND to 0 (unstranded), 1 (forward) or 2 (reverse)}
mkdir -p 14_Expression
featureCounts -T 6 -p --countReadPairs -s "$STRAND" -t exon -g gene_id \
  -a 03_Reference/gencode.v50.annotation.gtf \
  -o "14_Expression/${S}_gene_counts.tsv" "06_BAM/$S.sorted.bam"
