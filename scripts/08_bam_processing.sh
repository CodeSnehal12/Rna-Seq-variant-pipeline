#!/usr/bin/env bash
# STATUS: Partly recorded (sorting outputs and checks). Read-group and
# duplicate-marking commands are Reference.
# Usage: bash scripts/08_bam_processing.sh <sample>
set -euo pipefail
S=${1:?sample name}
mkdir -p 06_BAM 07_Metrics
samtools sort -@ 4 -o "06_BAM/$S.sorted.bam" "05_Alignment/${S}_Aligned.out.bam"
samtools index "06_BAM/$S.sorted.bam"
samtools quickcheck -v "06_BAM/$S.sorted.bam"
samtools stats "06_BAM/$S.sorted.bam" > "07_Metrics/${S}_samtools_stats.txt"
gatk AddOrReplaceReadGroups -I "06_BAM/$S.sorted.bam" -O "06_BAM/$S.RG.bam" \
  --RGID "$S" --RGSM "$S" --RGLB lib1 --RGPL ILLUMINA --RGPU unit1
gatk MarkDuplicates -I "06_BAM/$S.RG.bam" -O "06_BAM/$S.markdup.bam" \
  -M "07_Metrics/${S}_duplicate_metrics.txt"
samtools index "06_BAM/$S.markdup.bam"
samtools flagstat "06_BAM/$S.markdup.bam" > "07_Metrics/${S}_flagstat.txt"
