#!/usr/bin/env bash
# Step 3: genome-wide mutation calling (breseq 0.38.1, polymorphism mode)
# Input:  reads and the annotated reference (.gbff)
# Output: $OUTDIR/breseq/<sample>/ (output/index.html, output/output.gd)
set -euo pipefail
SAMPLE="$1"
source config/params.conf
mkdir -p "$OUTDIR/breseq"

# The original analysis ran breseq on the raw reads. To use trimmed reads instead,
# change READS to "$OUTDIR/trimmed/${SAMPLE}_R1.fastq.gz" and the matching R2 path.
READ1="$READS_DIR/${SAMPLE}${R1_SUFFIX}"
READ2="$READS_DIR/${SAMPLE}${R2_SUFFIX}"

# -p: polymorphism mode (detects mixed populations)
breseq -p -j "$THREADS" -r "$REFERENCE_GBFF" -o "$OUTDIR/breseq/$SAMPLE" "$READ1" "$READ2"
