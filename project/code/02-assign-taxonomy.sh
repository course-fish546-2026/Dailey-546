#!/usr/bin/env bash
set -eo pipefail

project_dir="$HOME/Dailey-546"
output_dir="$project_dir/project/data/processed"
reads="$output_dir/16s-rep-seqs.qza"
classifier="${1:-$project_dir/project/data/reference/silva-138.2-klind-classifier.qza}"

# Verify the two inputs before activating QIIME 2.
for input in "$reads" "$classifier"; do
    if [[ ! -r "$input" ]]; then
        printf 'Cannot read input artifact: %s\n' "$input" >&2
        exit 1
    fi
done

source /opt/anaconda/anaconda3/etc/profile.d/conda.sh
conda activate qiime2-2026.7

# Apply the trained SILVA V3-V4 classifier to the DADA2 representative sequences.
# The output artifact contains a taxonomy assignment and confidence score per ASV.
qiime feature-classifier classify-sklearn \
    --i-classifier "$classifier" \
    --i-reads "$reads" \
    --o-classification "$output_dir/16s-taxonomy.qza"

# Create a browsable table of ASV taxonomy assignments for review
qiime metadata tabulate \
    --m-input-file "$output_dir/16s-taxonomy.qza" \
    --o-visualization "$output_dir/16s-taxonomy.qzv"
