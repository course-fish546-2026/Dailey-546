# Polar bear 16S workflow

Run commands from the `Dailey-546` repository root on Raven. The QIIME 2 steps use the `qiime2-2026.7` Conda environment.

## Code map

| File                                | What it does                                                                                                                                     |
|------------------------------------|------------------------------------|
| `01-summarize-and-trim.sh`          | Generates the FASTQ manifest, imports and summarizes raw reads, trims V3--V4 primers with Cutadapt, and infers ASVs with DADA2.                  |
| `02-assign-taxonomy.sh`             | Applies the trained SILVA 138.2 V3--V4 classifier to the representative ASV sequences.                                                           |
| `03-alpha-rarefaction.Rmd`          | Summarizes per-sample read counts and plots exploratory alpha rarefaction curves.                                                                |
| `04-build-phylogenetic-tree.sh`     | Uses SEPP and the SILVA 128 reference to place ASVs in a phylogenetic tree.                                                                      |
| `05-run-core-metrics.sh`            | Matches ASVs to the tree and calculates exploratory phylogenetic diversity metrics. The default sampling depth is 20,000 reads.                  |
| `06-export-figure-inputs.sh`        | Exports the QIIME 2 ASV counts and taxonomy as TSV files for R.                                                                                  |
| `07-prepare-figure-data.R`          | Audits samples, filters bacterial ASVs, and calculates Shannon diversity and Bray--Curtis PCoA separately for vaginal and vulvar samples.        |
| `08-plot-reproductive-microbiome.R` | Draws the FISH 546 zoo--wild comparison and writes a caption.                                                                                    |
| `generate_manifest.py`              | Pairs forward and reverse FASTQs and removes trailing sample-number suffixes such as `_S84` from manifest sample IDs. Step 01 calls this helper. |
| `qiime_exploration.Rmd`             | Original exploratory notebook for rarefaction, SEPP, and core metrics at 30,000 reads.                                                           |

## Inputs and outputs

-   Raw paired-end FASTQs live in `project/data/raw/` on Raven and are excluded from Git.
-   Verify the FASTQs from the repository root with `sha256sum -c project/data/raw-checksums.sha256`.
-   Sample metadata are in `project/data/metadata.tsv`.
-   QIIME 2 reference artifacts are kept in `project/data/reference/`.
-   The generated manifest is `project/data/manifest.generated.tsv`. It contains Raven-specific paths and is ignored by Git.
-   The numbered workflow writes generated artifacts and tables to `project/data/processed/`.

### Luna's sample selection

There were replicates from one bear from 2024 and 2025 (PB05). I made the post-hoc decision to keep Luna's 2025 vaginal and vulvar samples (`PB05_VG02` and `PB05_VU02`) and exclude the corresponding 2024 samples (`PB05_VG01` and `PB05_VU01`). This gives PB05 one sample per site, like the rest of the individuals in this study cohort.

From the repository root, save the exclusions and prepare the figure data:

``` bash
printf '%s\n' PB05_VG01 PB05_VU01 > project/data/figure-exclusions.txt
Rscript project/code/07-prepare-figure-data.R project/data/metadata.tsv project/data/figure-exclusions.txt
```

After Step 07 succeeds, generate the figure:

``` bash
Rscript project/code/08-plot-reproductive-microbiome.R
```

\`\`\`\`

The Step 07 run retained **15 wild and 6 zoo bears for vaginal samples** and **16 wild and 6 zoo bears for vulvar samples**. The audit, figure, and caption go in `project/data/processed/figure-data/`.

## Exploratory core metrics

Before choosing a depth for Step 05, check where diversity levels off and how many complete within-bear pairs remain in the final filtered, tree-matched table. The 20,000 and 30,000 read runs are exploratory.
