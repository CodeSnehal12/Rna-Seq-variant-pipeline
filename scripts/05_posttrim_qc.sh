#!/usr/bin/env bash
# STATUS: Recorded.
# Usage: bash scripts/05_posttrim_qc.sh <sample>
set -euo pipefail
S=${1:?sample name}
mkdir -p 02_Trimmed/posttrim_fastqc
fastqc -t 6 --outdir 02_Trimmed/posttrim_fastqc \
  "02_Trimmed/${S}_R1.trimmed.fastq.gz" \
  "02_Trimmed/${S}_R2.trimmed.fastq.gz"
multiqc 02_Trimmed/posttrim_fastqc -o 02_Trimmed -n "${S}_PostTrim_MultiQC.html"
