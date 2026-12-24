#!/usr/bin/env bash
# STATUS: Recorded. File integrity, read counts and first/last headers.
# Usage: bash scripts/01_input_check.sh R1.fastq.gz R2.fastq.gz
set -euo pipefail
R1=${1:?R1 FASTQ}; R2=${2:?R2 FASTQ}
ls -lh "$R1" "$R2"
for f in "$R1" "$R2"; do
  gzip -t "$f"
  echo "$f : $(zcat "$f" | awk 'END {print NR/4}') reads"
  echo "First header: $(zcat "$f" | awk 'NR==1')"
  echo "Last header:  $(zcat "$f" | tail -n 4 | awk 'NR==1')"
done
