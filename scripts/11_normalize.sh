#!/usr/bin/env bash
# STATUS: Reference.
# Usage: bash scripts/11_normalize.sh <sample>
set -euo pipefail
S=${1:?sample name}
REF=03_Reference/GRCh38.fa
mkdir -p 09_Variants/Normalized
for C in HaplotypeCaller VarDict VarScan; do
  IN=09_Variants/$C/$S.vcf
  [ -f "$IN" ] || IN=$IN.gz
  OUT=09_Variants/Normalized/$S.$C.norm.vcf.gz
  bcftools reheader --fai "$REF.fai" "$IN" \
    | bcftools sort -Ou \
    | bcftools norm -f "$REF" -m -any -Oz -o "$OUT"
  bcftools index -f -t "$OUT"
done
