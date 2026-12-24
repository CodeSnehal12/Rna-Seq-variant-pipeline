#!/usr/bin/env bash
# STATUS: ApplyBQSR is Recorded; the other commands are Reference.
# Usage: bash scripts/09_gatk_rnaseq.sh <sample>
set -euo pipefail
S=${1:?sample name}
REF=03_Reference/GRCh38.fa
DBSNP=03_Reference/dbsnp.vcf.gz
mkdir -p 08_GATK
[ -f "${REF%.fa}.dict" ] || gatk CreateSequenceDictionary -R "$REF"
# GATK needs a .tbi index; "bcftools index" without -t writes .csi
[ -f "$DBSNP.tbi" ] || bcftools index -t "$DBSNP"

gatk SplitNCigarReads -R "$REF" -I "06_BAM/$S.markdup.bam" -O "08_GATK/$S.split.bam"
gatk BaseRecalibrator -R "$REF" -I "08_GATK/$S.split.bam" \
  --known-sites "$DBSNP" -O "08_GATK/$S.recal.table"
gatk ApplyBQSR \
  -R "$REF" \
  -I "08_GATK/$S.split.bam" \
  --bqsr-recal-file "08_GATK/$S.recal.table" \
  -O "08_GATK/$S.recalibrated.bam"
