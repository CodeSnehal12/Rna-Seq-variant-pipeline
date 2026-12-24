# TranseqALL: RNA-seq variant calling and prioritization

A workflow for paired-end RNA-seq data that calls variants with three callers, combines their evidence, annotates transcript-level effects and prioritizes candidates against a leukemia gene panel.

> **Research use only.** This is not a clinical or diagnostic tool. The repository is a work in progress: not every stage has a script yet.

## Workflow

```mermaid
flowchart TD
    A[Paired-end FASTQ] --> B[fastp trimming]
    B --> C[FastQC + MultiQC]
    C --> D[STAR 2-pass alignment, GRCh38]
    D --> E[Sort, read groups, mark duplicates]
    E --> F[GATK SplitNCigarReads + BQSR]
    F --> G[HaplotypeCaller]
    E -.-> H[VarDict]
    E -.-> I[VarScan]
    G --> J[Normalize and combine callers]
    H --> J
    I --> J
    J --> K[SnpEff annotation]
    K --> L[Candidate prioritization]
    L --> M[Gene panel, ClinVar, expression]
```

Dotted lines: the exact input BAM for VarDict and VarScan is still to be confirmed.

## Stages

| # | Stage | Tools | Script |
|---|-------|-------|--------|
| 1 | Trimming and QC | fastp, FastQC, MultiQC | `scripts/01_preprocess_qc.sh` |
| 2 | Alignment | STAR | to be added |
| 3 | BAM processing | samtools and others | to be added |
| 4 | RNA-seq BAM preparation | GATK | `scripts/04_apply_bqsr.sh` (ApplyBQSR only) |
| 5 | Variant calling | HaplotypeCaller, VarDict, VarScan | to be added |
| 6 | Normalization and integration | bcftools, custom code | to be added |
| 7 | Annotation | SnpEff | to be added |
| 8 | Prioritization | custom code | to be added |
| 9 | Panel, ClinVar and expression | bcftools, custom code | to be added |

## Prioritization logic

**Evidence tiers** count how many callers passed their filters:

| Tier | Callers passing |
|------|-----------------|
| 1 | 3 |
| 2 | 2 |
| 3 | 1 |
| 4 | 0 |

1. Protein-coding candidates are extracted from the transcript-level SnpEff annotations.
2. A high-evidence loss-of-function shortlist keeps Tier 1 and 2 variants that are frameshift, stop gained, stop lost, start lost, splice acceptor, splice donor or exon loss.
3. Candidates are reviewed with transcript metadata (MANE Select, APPRIS, TSL), a gene panel, exact-allele ClinVar matching and gene-level counts.

## Software and references

| Tool | Version |
|------|---------|
| fastp | 1.4.0 |
| FastQC | 0.13.0 |
| MultiQC | 1.35 |
| STAR | 2.7.10b |
| GATK | 4.6.2.0 |
| samtools | 1.25 |
| bcftools | 1.25 |
| VarDict (vardict-java) | 1.8.4 (one VCF header reports 1.8.2) |
| SnpEff | 5.4c |
| OpenJDK (for SnpEff) | 27 |

References: GRCh38, GENCODE v50 (custom SnpEff database), dbSNP and ClinVar.

## Usage

Run on Linux or WSL from a project folder laid out like this:

```text
00_RawData/     <sample>_R1.fastq.gz, <sample>_R2.fastq.gz
03_Reference/   GRCh38.fa and other reference files
08_GATK/        GATK inputs and outputs
scripts/
```

```bash
bash scripts/01_preprocess_qc.sh SAMPLE01

# After the alignment and GATK preparation steps:
bash scripts/04_apply_bqsr.sh SAMPLE01
```

Set `RAW_DIR`, `THREADS` or `REF` to override the defaults.

## Limitations

- RNA-seq only detects variants in expressed regions and is affected by splicing, allele-specific expression and RNA editing.
- Without matched normal DNA, somatic status cannot be established.
- Agreement between callers is not experimental validation.
- A ClinVar match or panel-gene overlap does not establish clinical significance.

## Data availability

No sequencing data, variant calls or clinical information are included in this repository.
