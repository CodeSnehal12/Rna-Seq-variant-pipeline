#!/usr/bin/env bash
# STATUS: Recorded.
# Usage: bash scripts/04_fastp_trim.sh <sample>
set -euo pipefail
S=${1:?sample name}; IN=${IN:-00_RawData/paired}
mkdir -p 02_Trimmed 12_Logs
fastp \
  -i "$IN/${S}_R1.fastq.gz" \
  -I "$IN/${S}_R2.fastq.gz" \
  -o "02_Trimmed/${S}_R1.trimmed.fastq.gz" \
  -O "02_Trimmed/${S}_R2.trimmed.fastq.gz" \
  --detect_adapter_for_pe \
  --qualified_quality_phred 20 \
  --unqualified_percent_limit 30 \
  --length_required 50 \
  --thread 6 \
  --html "02_Trimmed/${S}_fastp.html" \
  --json "02_Trimmed/${S}_fastp.json" \
  2>&1 | tee "12_Logs/${S}_fastp.log"
