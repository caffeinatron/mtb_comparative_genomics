#!/usr/bin/env bash
# Step 2: lineage, spoligotype and drug-resistance prediction (TB-Profiler 4.4.1)
# Input:  trimmed reads from step 1
# Output: $OUTDIR/tbprofiler/results/<sample>.results.{json,txt,csv}
set -euo pipefail
SAMPLE="$1"
source config/params.conf
mkdir -p "$OUTDIR/tbprofiler"

# On a fresh install, you may need to run `tb-profiler update_tbdb` once.
# Check available options with: tb-profiler profile --help
tb-profiler profile \
    -1 "$OUTDIR/trimmed/${SAMPLE}_R1.fastq.gz" \
    -2 "$OUTDIR/trimmed/${SAMPLE}_R2.fastq.gz" \
    -p "$SAMPLE" \
    -t "$THREADS" \
    --dir "$OUTDIR/tbprofiler" \
    --txt --csv --spoligotype
