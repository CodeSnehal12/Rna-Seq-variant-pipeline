#!/usr/bin/env bash
# STATUS: Partly recorded (MultiQC recorded; FastQC call is the standard form).
# Usage: bash scripts/03_raw_qc.sh <sample>
set -euo pipefail
S=${1:?sample name}; IN=${IN:-00_RawData/paired}
mkdir -p "01_QC/${S}_fastqc"
fastqc -t 6 --outdir "01_QC/${S}_fastqc" "$IN/${S}_R1.fastq.gz" "$IN/${S}_R2.fastq.gz"
multiqc "01_QC/${S}_fastqc" -o "01_QC/${S}_multiqc" -n "${S}_MultiQC_Report.html"
