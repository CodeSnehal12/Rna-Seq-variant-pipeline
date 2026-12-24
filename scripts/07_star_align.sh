#!/usr/bin/env bash
# STATUS: Partly recorded. Two-pass mode, prefix and BAM type follow from the outputs;
# other options are unconfirmed. Check 05_Alignment/<sample>_Log.out.
# Usage: bash scripts/07_star_align.sh <sample>
set -euo pipefail
S=${1:?sample name}
mkdir -p 05_Alignment
STAR --runThreadN 6 \
  --genomeDir 04_STAR_Index \
  --readFilesIn "02_Trimmed/${S}_R1.trimmed.fastq.gz" "02_Trimmed/${S}_R2.trimmed.fastq.gz" \
  --readFilesCommand zcat \
  --twopassMode Basic \
  --outSAMtype BAM Unsorted \
  --outFileNamePrefix "05_Alignment/${S}_"
