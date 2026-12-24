#!/usr/bin/env bash
# STATUS: Partly recorded (exact allele matching with --pair-logic exact).
# Usage: bash scripts/15_clinvar_annotate.sh <sample>
set -euo pipefail
S=${1:?sample name}
CLINVAR=10_Annotation/External_Databases/ClinVar/clinvar.vcf.gz
D=11_Prioritization/results
mkdir -p "$D/ClinVar"

# ClinVar uses "1", GENCODE uses "chr1"
{ for c in {1..22} X Y; do echo "$c chr$c"; done; echo "MT chrM"; } > "$D/ClinVar/chr_map.txt"
bcftools annotate --rename-chrs "$D/ClinVar/chr_map.txt" -Oz -o "$D/ClinVar/clinvar.chr.vcf.gz" "$CLINVAR"
bcftools index -f -t "$D/ClinVar/clinvar.chr.vcf.gz"

bcftools sort -Oz -o "$D/ClinVar/$S.shortlist.vcf.gz" "$D/$S.high_evidence.vcf"
bcftools index -f -t "$D/ClinVar/$S.shortlist.vcf.gz"
bcftools annotate -a "$D/ClinVar/clinvar.chr.vcf.gz" \
  -c INFO/ALLELEID,INFO/CLNSIG,INFO/CLNREVSTAT,INFO/CLNDN \
  --pair-logic exact \
  -o "$D/ClinVar/$S.ClinVar_annotated.vcf" "$D/ClinVar/$S.shortlist.vcf.gz"
