#!/usr/bin/env bash
# STATUS: Partly recorded. Contig check was run; STAR values are the planned settings.
# Confirm against 04_STAR_Index/genomeParameters.txt, which stores the command used.
set -euo pipefail
REF=03_Reference/GRCh38.fa
GTF=03_Reference/gencode.v50.annotation.gtf
[ -f "$REF.fai" ] || samtools faidx "$REF"
missing=$(comm -23 <(awk '!/^#/ {print $1}' "$GTF" | sort -u) <(cut -f1 "$REF.fai" | sort -u))
if [ -n "$missing" ]; then echo "GTF contigs missing from FASTA: $missing"; exit 1; fi
mkdir -p 04_STAR_Index
if [ -n "$(ls -A 04_STAR_Index)" ]; then echo "04_STAR_Index is not empty"; exit 1; fi
STAR --runMode genomeGenerate \
  --runThreadN 6 \
  --genomeDir 04_STAR_Index \
  --genomeFastaFiles "$REF" \
  --sjdbGTFfile "$GTF" \
  --sjdbOverhang 149 \
  --genomeSAsparseD 3 \
  --genomeSAindexNbases 12 \
  --limitGenomeGenerateRAM 14000000000
