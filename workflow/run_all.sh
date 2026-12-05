#!/usr/bin/env bash
# Run the full pipeline.
# Usage: bash workflow/run_all.sh config/samples.tsv
set -euo pipefail

SAMPLES_FILE="${1:?Usage: bash workflow/run_all.sh config/samples.tsv}"
source config/params.conf
mkdir -p "$OUTDIR"

RUN_MAIN="conda run --no-capture-output -n $ENV_MAIN"
RUN_PHYLO="conda run --no-capture-output -n $ENV_PHYLO"

# Per-sample steps
tail -n +2 "$SAMPLES_FILE" | while read -r SAMPLE; do
    [ -z "$SAMPLE" ] && continue
    echo "=== Processing $SAMPLE ==="
    $RUN_MAIN bash workflow/01_qc_trim.sh "$SAMPLE"
    $RUN_MAIN bash workflow/02_tbprofiler.sh "$SAMPLE"
    $RUN_MAIN bash workflow/03_breseq.sh "$SAMPLE"
done

# Combine FastQC reports across samples
$RUN_MAIN multiqc "$OUTDIR/qc" -o "$OUTDIR/qc/multiqc" --force

# Review the MultiQC report before trusting the results below.

# Steps that use all samples together
$RUN_PHYLO bash workflow/04_snp_phylogeny.sh "$SAMPLES_FILE"
$RUN_MAIN Rscript workflow/05_merge_summary.R "$OUTDIR"

echo "Done. Results are in $OUTDIR/"
