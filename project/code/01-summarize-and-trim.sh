#!/usr/bin/env bash
# Run on the remote server with: bash qiime_initial_workflow.sh
set -eo pipefail

project_dir="$HOME/Dailey-546"
data_dir="$project_dir/project/data"
output_dir="$data_dir/processed"
manifest="$data_dir/manifest.generated.tsv"

source /opt/anaconda/anaconda3/etc/profile.d/conda.sh
conda activate qiime2-2026.7

mkdir -p "$output_dir"
# Generate the manifest at the same path used by QIIME 2 import.
# Only replace the previous manifest after the generator succeeds.
manifest_tmp=$(mktemp "$data_dir/manifest.generated.XXXXXX")
trap 'rm -f "$manifest_tmp"' EXIT
python3 "$project_dir/project/code/generate_manifest.py" "$data_dir/raw" > "$manifest_tmp"
mv "$manifest_tmp" "$manifest"
cd "$output_dir"

# 01. Import the paired-end FASTQs listed in the manifest.
# demux.qza contains per-sample forward and reverse reads with quality scores.
qiime tools import \
  --type 'SampleData[PairedEndSequencesWithQuality]' \
  --input-path "$manifest" \
  --input-format PairedEndFastqManifestPhred33V2 \
  --output-path demux.qza

# 02. Summarize the raw reads before trimming.
# demux.qzv displays read counts per sample and forward/reverse quality profiles.
qiime demux summarize \
  --i-data demux.qza \
  --o-visualization demux.qzv

# 03. Remove the V3–V4 primers using Cutadapt.
# 16s-demux.qza contains trimmed reads. 16s-cutadapt-stats.qza records trimming
# results. The discard option removes pairs that fail Cutadapt's primer check.
qiime cutadapt trim-paired \
  --i-demultiplexed-sequences demux.qza \
  --p-front-f 'CCTACGGGNGGCWGCAG' \
  --p-front-r 'GACTACHVGGGTATCTAATCC' \
  --p-discard-untrimmed \
  --p-cores 8 \
  --o-trimmed-sequences 16s-demux.qza \
  --o-stats 16s-cutadapt-stats.qza

# 04. Infer amplicon sequence variants (ASVs) with DADA2.
# DADA2 filters and denoises reads, tallies identical reads, merges pairs and
# removes chimeras. The table gives ASV counts per sample. The representative
# sequences artifact gives the sequence for each ASV.
# The 270/200 truncation lengths are from your existing workflow. Review the
# quality profiles and merge rates before deciding whether to keep them.
qiime dada2 denoise-paired \
  --i-demultiplexed-seqs 16s-demux.qza \
  --p-trunc-len-f 270 \
  --p-trunc-len-r 200 \
  --p-n-threads 16 \
  --o-table 16s-table.qza \
  --o-representative-sequences 16s-rep-seqs.qza \
  --o-denoising-stats 16s-dada2-stats.qza \
  --o-base-transition-stats 16s-dada2-error-model.qza

# 05. Tabulate DADA2 read retention.
# Open 16s-dada2-stats.qzv to review per-sample counts after filtering,
# denoising, merging and chimera removal, including samples labeled as controls.
# The base-transition artifact from step 04 holds error-model diagnostics.
qiime metadata tabulate \
  --m-input-file 16s-dada2-stats.qza \
  --o-visualization 16s-dada2-stats.qzv

printf 'QIIME 2 outputs are in %s\n' "$output_dir"
