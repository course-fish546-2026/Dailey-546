#!/usr/bin/env bash
# Export QIIME 2 artifacts for the R figure workflow.
set -eo pipefail

repo="${POLAR_BEAR_REPO:-$HOME/Dailey-546}"
processed="$repo/project/data/processed"
out="${3:-$processed/figure-inputs}"
table="${1:-$processed/16s-table.qza}"
taxonomy="${2:-$processed/16s-taxonomy.qza}"

for input in "$table" "$taxonomy"; do
    if [[ ! -r "$input" ]]; then
        printf 'Cannot read QIIME 2 input: %s\n' "$input" >&2
        exit 1
    fi
done

source /opt/anaconda/anaconda3/etc/profile.d/conda.sh
conda activate qiime2-2026.7
mkdir -p "$out"

# Export the original ASV counts and taxonomy.
qiime tools export --input-path "$table" --output-path "$out/counts"
qiime tools export --input-path "$taxonomy" --output-path "$out/taxonomy"

# Convert BIOM to a TSV that base R can read for figure creation
biom convert \
    --input-fp "$out/counts/feature-table.biom" \
    --output-fp "$out/asv-counts.tsv" --to-tsv
