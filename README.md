# Dailey · FISH 546 project

> How does the reproductive microbiome differ between zoo and wild female polar bears? I plan on using raw 16s data sequenced from swabs of different reproductive sites on both wild and zoo polar bears. These samples were collected as part of my MS research.

**Course:** FISH 546, Bioinformatics for Environmental Sciences, Autumn 2026 · [course site](https://sr320.github.io/course-fish546-2026/) · [my Project Proposal issue](https://github.com/sr320/course-fish546-2026/issues/%3Cnumber%3E) · [View the final compendium report](https://course-fish546-2026.github.io/Dailey-546/report.html)

## Endpoint

By Week 10, I will have developed a reproducible 16S rRNA gene analysis workflow and generate preliminary visualizations of bacterial community diversity and composition across anatomical sites in zoo-housed and wild polar bears.

## Repository map

| Path                      | What                                                                                                                  |
|---------------------------|-----------------------------------------------------------------------------------------------------------------------|
| `docs/`                   | report.html for publishing final report on github                                                                     |
| `code/`                   | Scripts and functions that turn data into output                                                                      |
| `output/`                 | Tables and figures written by code, one subfolder per week (`output/week03/`)                                         |
| `data/`                   | data for weekly exercises                                                                                             |
| `notebooks/`              | One Quarto entry per week: `week01.qmd`, `week02.qmd`, ... (start from `_template.qmd`)                               |
| `project/`                | project directory                                                                                                     |
| `project/code/`           | Scripts and functions that turn project data into output                                                              |
| `project/data/`           | houses both raw and processed project data, manifest and metadata, reference database + classifier, and raw checksums |
| `project/data/raw/`       | Raw inputs. **Never committed.** Source and checksums recorded in `data/README.md`                                    |
| `project/data/processed/` | QIIME outputs                                                                                                         |
| `project/docs/`           | Final report                                                                                                          |
| `fish546.Rproj`           | RStudio project file. Open it (**File → Open Project...**) every time you start work                                  |

## Reproducing

Analyses run on platform: x86_64-pc-linux-gnu Raven

R version: 4.2.3 (2023-03-15)

## Data availability

The raw paired-end 16S V3--V4 sequencing reads are stored on Raven in `~/Dailey-546/project/data/raw/` as FASTQ files. The raw reads are excluded from Git.

Filenames follow the pattern `<sample-id>_S<number>_R<read>_001.fastq.gz`. For example, the two files for sample `PB01_END01` are `PB01_END01_S1_R1_001.fastq.gz` and `PB01_END01_S1_R2_001.fastq.gz`. `R1` and `R2` identify the forward and reverse reads, respectively. The manifest generator removes the `_S<number>` suffix from the sample ID column and preserves the original filenames in the FASTQ paths.

SHA-256 checksums for the raw FASTQs are recorded in `project/data/raw-checksums.sha256`. To verify the files, run this command from the repository root on Raven:

```         
sha256sum -c project/data/raw-checksums.sha256
```
