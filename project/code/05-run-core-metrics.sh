#!/usr/bin/env bash
# Usage: bash project/code/05-run-core-metrics.sh [depth] [metadata.tsv] [feature-table.qza]
set -eo pipefail

project_dir="$HOME/Dailey-546"
processed="$project_dir/project/data/processed"
depth="${1:-20000}"
metadata="${2:-$project_dir/project/data/metadata.tsv}"
table="${3:-$processed/16s-table.qza}"
tree="$processed/insertion-tree.qza"

if [[ ! "$depth" =~ ^[1-9][0-9]*$ ]]; then
    printf 'Sampling depth must be a positive integer.\n' >&2
    exit 1
fi

for input in "$table" "$tree" "$metadata"; do
    if [[ ! -r "$input" ]]; then
        printf 'Cannot read input: %s\n' "$input" >&2
        exit 1
    fi
done

source /opt/anaconda/anaconda3/etc/profile.d/conda.sh
conda activate qiime2-2026.7

# Give each run its own folder so a sensitivity run can be kept alongside it.
out=$(mktemp -d "$processed/core-metrics-${depth}.XXXXXX")
metrics="$out/metrics"
printf 'Step 5 outputs: %s\n' "$out"

# Keep ASVs present in the SEPP tree. Save excluded ASVs for review.
qiime fragment-insertion filter-features \
    --i-table "$table" \
    --i-tree "$tree" \
    --o-filtered-table "$out/table-in-tree.qza" \
    --o-removed-table "$out/table-not-in-tree.qza"

# Summarize the tree-matched table before rarefaction.
qiime feature-table summarize \
    --i-table "$out/table-in-tree.qza" \
    --output-dir "$out/table-before-rarefaction"

# Rarefy to the requested depth and compute alpha diversity, beta diversity,
# and ordinations. Samples below the requested depth are dropped.
qiime diversity core-metrics-phylogenetic \
    --i-table "$out/table-in-tree.qza" \
    --i-phylogeny "$tree" \
    --m-metadata-file "$metadata" \
    --p-sampling-depth "$depth" \
    --output-dir "$metrics"

# Summarize the rarefied table so you can compare sample IDs before and after.
qiime feature-table summarize \
    --i-table "$metrics/rarefied_table.qza" \
    --output-dir "$out/table-after-rarefaction"

# Put all four per-sample alpha diversity metrics in one browsable table.
qiime metadata tabulate \
    --m-input-file "$metrics/observed_features_vector.qza" \
    --m-input-file "$metrics/shannon_vector.qza" \
    --m-input-file "$metrics/evenness_vector.qza" \
    --m-input-file "$metrics/faith_pd_vector.qza" \
    --o-visualization "$out/alpha-diversity.qzv"
