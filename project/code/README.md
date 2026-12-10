# code/

This directory contains the QIIME 2 workflow for paired-end V3--V4 16S reads. The scripts use the `qiime2-2026.7` Conda environment.

## Code map

| File                            | What it does                                                                                                                                            | Main outputs                                                                                        |
|------------------------|------------------------|------------------------|
| `01-summarize-and-trim.sh`      | Generates the FASTQ manifest, imports and summarizes raw reads, removes primers with Cutadapt, and infers amplicon sequence variants (ASVs) with DADA2. | `demux.qzv`, `16s-demux.qza`, `16s-table.qza`, `16s-rep-seqs.qza`, and `16s-dada2-stats.qzv`        |
| `02-assign-taxonomy.sh`         | Applies the trained SILVA 138.2 V3--V4 classifier to the representative ASV sequences.                                                                  | `16s-taxonomy.qza` and `16s-taxonomy.qzv`                                                           |
| `03-alpha-rarefaction.Rmd`      | Summarizes per-sample read counts and plots exploratory alpha rarefaction curves. Run its Bash chunk on Raven.                                          | Table summaries and `16s-alpha-rarefaction-150k.qzv` in `project/data/processed/alpha-rarefaction/` |
| `04-build-phylogenetic-tree.sh` | Uses SEPP and the SILVA 128 reference to place the ASVs in a phylogenetic tree.                                                                         | `insertion-tree.qza` and `insertion-placements.qza`                                                 |
| `generate_manifest.py`          | Pairs forward and reverse FASTQs and removes trailing sample-number suffixes such as `_S84` from the manifest's sample IDs. Step 01 calls this helper.  | `project/data/manifest.generated.tsv`                                                               |
| `qiime_exploration.Rmd`         | Original exploratory notebook for rarefaction, SEPP, and core metrics at 30,000 reads.                                                                  | Exploratory output under `output/project/` when run with its original paths                         |

## Data and references

-   Raw paired-end FASTQs live in `project/data/raw/` on Raven and are excluded from Git.
-   SHA-256 checksums are recorded in `project/data/raw-checksums.sha256`. From the repository root, verify them with `sha256sum -c project/data/raw-checksums.sha256`.
-   The generated manifest contains Raven-specific FASTQ paths and is ignored by Git.
-   The numbered workflow writes QIIME 2 artifacts and visualizations to `project/data/processed/`.

## Choosing a depth for core metrics

Use the Step 03 rarefaction curves to see where diversity starts to level off. Before choosing a sampling depth, check how many samples and complete within-bear pairs remain at that depth in the final filtered table matched to the phylogenetic tree. Run core metrics as a separate step after tree construction.

## Exploratory core metrics

Before choosing a depth for Step 05, check where diversity levels off and how many complete within-bear pairs remain in the final filtered, tree-matched table. The 20,000 and 30,000 read runs are exploratory.


### PB05 sample selection

There were replicates from one bear from 2024 and 2025 (PB05). I made the post-hoc decision to keep PB05's 2025 vaginal and vulvar samples (`PB05_VG02` and `PB05_VU02`) and exclude the corresponding 2024 samples (`PB05_VG01` and `PB05_VU01`). This gives PB05 one sample per site, like the rest of the individuals in this study cohort.

From the repository root, save the exclusions and prepare the figure data:

``` bash
printf '%s\n' PB05_VG01 PB05_VU01 > project/data/figure-exclusions.txt
Rscript project/code/07-prepare-figure-data.R project/data/metadata.tsv project/data/figure-exclusions.txt
```

After Step 07 succeeds, generate the figure:

``` bash
Rscript project/code/08-plot-reproductive-microbiome.R
```

The Step 07 run retained **15 wild and 6 zoo bears for vaginal samples** and **16 wild and 6 zoo bears for vulvar samples**. The audit, figure, and caption go in `project/data/processed/figure-data/`.
