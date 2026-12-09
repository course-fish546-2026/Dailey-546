#!/usr/bin/env bash
set -eo pipefail

project_dir="$HOME/Dailey-546"
out="$project_dir/project/data/processed"
seqs="$out/16s-rep-seqs.qza"
reference="${1:-$project_dir/project/data/reference/sepp-refs-silva-128.qza}"

for input in "$seqs" "$reference"; do
    if [[ ! -r "$input" ]]; then
        printf 'Cannot read input artifact: %s\n' "$input" >&2
        exit 1
    fi
done

source /opt/anaconda/anaconda3/etc/profile.d/conda.sh
conda activate qiime2-2026.7

# Place the DADA2 representative ASV sequences into the SILVA reference tree
# The resulting tree is an input for phylogenetic diversity in Step 5
# The placements artifact records where SEPP placed the sequences
qiime fragment-insertion sepp \
  --i-representative-sequences "$seqs" \
  --i-reference-database "$reference" \
  --p-threads 16 \
  --o-tree "$out/insertion-tree.qza" \
  --o-placements "$out/insertion-placements.qza"
