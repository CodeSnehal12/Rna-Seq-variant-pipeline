#!/usr/bin/env bash
# STATUS: Reference (database name and output names are Recorded).
# Usage: bash scripts/13_snpeff_annotate.sh <sample>
set -euo pipefail
S=${1:?sample name}
DB=GRCh38_GENCODE50
DIR=10_Annotation/SnpEff
CFG=$DIR/snpEff.config
mkdir -p "$DIR/data/$DB" "$DIR/output"

[ -f "$CFG" ] || printf 'data.dir = ./data/\n%s.genome : Homo_sapiens\n' "$DB" > "$CFG"
if [ ! -f "$DIR/data/$DB/snpEffectPredictor.bin" ]; then
  cp 03_Reference/gencode.v50.annotation.gtf "$DIR/data/$DB/genes.gtf"
  cp 03_Reference/GRCh38.fa "$DIR/data/$DB/sequences.fa"
  snpEff -Xmx12g build -gtf22 -noCheckCds -noCheckProtein -c "$CFG" "$DB"
fi

for C in HaplotypeCaller VarDict VarScan; do
  snpEff -Xmx8g ann -noStats -c "$CFG" "$DB" "09_Variants/Normalized/$S.$C.norm.vcf.gz" \
    > "$DIR/output/$S.$C.annotated.vcf"
done
