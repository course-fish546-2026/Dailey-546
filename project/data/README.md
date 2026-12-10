

## Inputs and outputs

-   Raw paired-end FASTQs live in `project/data/raw/` on Raven and are excluded from Git.
-   Verify the FASTQs from the repository root with `sha256sum -c project/data/raw-checksums.sha256`.
-   Sample metadata are in `project/data/metadata.tsv`.
-   QIIME 2 reference artifacts are kept in `project/data/reference/`.
-   The generated manifest is `project/data/manifest.generated.tsv`. It contains Raven-specific paths and is ignored by Git.
-   The numbered workflow writes generated artifacts and tables to `project/data/processed/`.

