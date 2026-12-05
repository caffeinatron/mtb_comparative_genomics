#!/usr/bin/env bash
# Step 1: quality control and adapter trimming (Galaxy: FastQC, Trimmomatic)
# Input:  $READS_DIR/<sample>_R1.fastq.gz and _R2.fastq.gz
# Output: $OUTDIR/qc/raw/, $OUTDIR/qc/trimmed/, $OUTDIR/trimmed/<sample>_R1/_R2.fastq.gz
set -euo pipefail
SAMPLE="$1"
source config/params.conf

R1="$READS_DIR/${SAMPLE}${R1_SUFFIX}"
R2="$READS_DIR/${SAMPLE}${R2_SUFFIX}"
mkdir -p "$OUTDIR/qc/raw" "$OUTDIR/qc/trimmed" "$OUTDIR/trimmed"

# Locate the adapter file shipped with the conda Trimmomatic package
ADAPTERS=$(find "$CONDA_PREFIX/share" -name "$ADAPTER_FILE" 2>/dev/null | head -n 1)
[ -n "$ADAPTERS" ] || { echo "Adapter file $ADAPTER_FILE not found"; exit 1; }

# FastQC on raw reads
fastqc -t "$THREADS" -o "$OUTDIR/qc/raw" "$R1" "$R2"

# Trimmomatic (paired-end)
trimmomatic PE -threads "$THREADS" -phred33 \
    "$R1" "$R2" \
    "$OUTDIR/trimmed/${SAMPLE}_R1.fastq.gz" "$OUTDIR/trimmed/${SAMPLE}_R1.unpaired.fastq.gz" \
    "$OUTDIR/trimmed/${SAMPLE}_R2.fastq.gz" "$OUTDIR/trimmed/${SAMPLE}_R2.unpaired.fastq.gz" \
    ILLUMINACLIP:"$ADAPTERS":2:30:10 $TRIM_OPTS

# FastQC on trimmed reads
fastqc -t "$THREADS" -o "$OUTDIR/qc/trimmed" \
    "$OUTDIR/trimmed/${SAMPLE}_R1.fastq.gz" "$OUTDIR/trimmed/${SAMPLE}_R2.fastq.gz"
