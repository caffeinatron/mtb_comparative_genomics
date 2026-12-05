#!/usr/bin/env bash
# Step 4: SNP-based phylogeny (local alternative to the CSI Phylogeny web server)
# Input:  reads for all samples, reference, optional M. canettii outgroup
# Output: $OUTDIR/phylogeny/core.aln, tree.nwk
# Note: Snippy + FastTree is similar in approach to CSI Phylogeny but not identical,
# so trees can differ slightly. State which was used.
set -euo pipefail
SAMPLES_FILE="$1"
source config/params.conf

PHYLO_DIR="$OUTDIR/phylogeny"
SNIPPY_DIR="$PHYLO_DIR/snippy"
mkdir -p "$SNIPPY_DIR"

# Call SNPs per sample (raw reads, as in the original analysis)
tail -n +2 "$SAMPLES_FILE" | while read -r S; do
    [ -z "$S" ] && continue
    snippy --cpus "$THREADS" --outdir "$SNIPPY_DIR/$S" --ref "$REFERENCE_FASTA" \
        --R1 "$READS_DIR/${S}${R1_SUFFIX}" --R2 "$READS_DIR/${S}${R2_SUFFIX}" \
        --mincov "$SNP_MIN_DEPTH" --minqual "$SNP_MIN_QUAL" \
        --mapqual "$SNP_MIN_MAPQ" --minfrac "$SNP_MIN_FRAC" --force
done

# Outgroup (M. canettii) used to root the tree
if [ -n "${OUTGROUP_FASTA:-}" ]; then
    snippy --cpus "$THREADS" --outdir "$SNIPPY_DIR/outgroup" --ref "$REFERENCE_FASTA" \
        --ctgs "$OUTGROUP_FASTA" --force
fi

# Core SNP alignment (optionally masking regions such as PE/PPE genes)
MASK_ARG=()
[ -n "${EXCLUDE_BED:-}" ] && MASK_ARG=(--mask "$EXCLUDE_BED")
snippy-core --ref "$REFERENCE_FASTA" --prefix "$PHYLO_DIR/core" \
    ${MASK_ARG[@]+"${MASK_ARG[@]}"} "$SNIPPY_DIR"/*/

# Maximum-likelihood tree
FastTree -nt -gtr "$PHYLO_DIR/core.aln" > "$PHYLO_DIR/tree.nwk"

echo "Tree written to $PHYLO_DIR/tree.nwk. Root on the outgroup and annotate in iTOL."
