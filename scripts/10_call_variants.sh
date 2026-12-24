#!/usr/bin/env bash
# STATUS: Reference. The input BAM for VarDict and VarScan is unconfirmed.
# Usage: REGIONS=regions.bed bash scripts/10_call_variants.sh <sample>
set -euo pipefail
S=${1:?sample name}
REGIONS=${REGIONS:?set REGIONS to the 4-column BED file used for VarDict}
REF=03_Reference/GRCh38.fa
BAM=08_GATK/$S.recalibrated.bam
mkdir -p 09_Variants/{HaplotypeCaller,VarDict,VarScan}

# HaplotypeCaller, then GATK's RNA-seq hard filters
gatk HaplotypeCaller -R "$REF" -I "$BAM" \
  --dont-use-soft-clipped-bases true -stand-call-conf 20 \
  -O "09_Variants/HaplotypeCaller/$S.raw.vcf.gz"
gatk VariantFiltration -R "$REF" -V "09_Variants/HaplotypeCaller/$S.raw.vcf.gz" \
  --window 35 --cluster 3 \
  --filter-name FS --filter-expression "FS > 30.0" \
  --filter-name QD --filter-expression "QD < 2.0" \
  -O "09_Variants/HaplotypeCaller/$S.vcf.gz"

vardict-java -th 6 -G "$REF" -f 0.01 -N "$S" -b "$BAM" -c 1 -S 2 -E 3 -g 4 "$REGIONS" \
  | teststrandbias.R \
  | var2vcf_valid.pl -N "$S" -E -f 0.01 > "09_Variants/VarDict/$S.vcf"

samtools mpileup -B -f "$REF" "$BAM" > "09_Variants/VarScan/$S.mpileup"
varscan mpileup2cns "09_Variants/VarScan/$S.mpileup" --variants --output-vcf 1 \
  > "09_Variants/VarScan/$S.vcf"
