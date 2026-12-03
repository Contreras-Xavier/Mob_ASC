[README_mobASC.md](https://github.com/user-attachments/files/35824107/README_mobASC.md)
# Mob-ASC cross-species and human injury analyses

R code supporting **Figure 8** and **Supplementary Figure 9** of the Mob-ASC study. The analyses compare mouse and human subcutaneous adipose stromal cell (ASC/ASPC) states and evaluate Mob-ASC-like transcriptional programs and adipocyte-like states in injured human skeletal muscle.

## Data required

The principal inputs are the mouse **ungrafted day-0 ASC** single-cell dataset, the human subcutaneous adipose stromal cell atlas from **Emont et al.**, and the human muscle-injury dataset **GSE306977**. Upstream analyses use Seurat objects, cluster annotations, gene-orthologue mappings, signature definitions, and subject/time-point metadata.

The repository contains R code but **does not contain these single-cell datasets or the processed figure-source CSV files**. For plotting from processed results, obtain the ten CSV tables identified in `docs/LOCAL_FIGURE_INPUTS.csv` (see also `docs/FIGURE_CODE_MAP.csv`). Place them in `data/figure_source/` under the exact `staged_filename` names listed in that table. The `expected_project_relative_path` column identifies the original analysis outputs; it is **not** a public download address. These CSV tables must be made available separately for an independent reproduction from processed results.

## Reproduce panels from processed result tables

1. Install R and the R packages `ggplot2` and `ggalluvial`.
2. Download or clone this repository. Create `data/figure_source/` and place the ten required CSV files there, using the filenames in `docs/LOCAL_FIGURE_INPUTS.csv`.
3. From an R session with its working directory set to the repository root, run:

```r
Sys.setenv(MOBASC_REPO_ROOT = normalizePath(getwd(), winslash = "/"))
source("scripts/check_staged_values.R")
source("scripts/plot_panels_from_tables.R")
```

The scripts write PDF and PNG plots to `local_outputs/`. The validation script checks selected figure-defining values and control assignments, including the use of **day-8 contralateral controls** for the day-8 Mob-ASC signature comparison; the other injury time points use subject-matched baseline controls.

## Analyses and panel mapping

- **Fig. 8A–B:** Emont male SAT-to-mouse ASC label transfer and donor-balanced Spearman correlations.
- **Fig. 8C–D:** Human muscle FAP Mob-ASC signature kinetics and human hASPC signature enrichment.
- **Fig. 8E:** Whole-atlas stringent adipocyte-like nuclei kinetics.
- **Supplementary Fig. 9A–C:** Emont female label transfer, cross-species marker comparison, and patient-level matched-control signature comparisons.
- **Supplementary Fig. 9D–E:** Cluster-17 adipocyte-like kinetics and cluster 5 versus 17 adipogenic commitment.

`docs/FIGURE_CODE_MAP.csv` links individual panels to the upstream R scripts and corresponding result tables. Scripts in `analysis/` and `upstream/` document how these tables were derived from the underlying single-cell datasets. These scripts may require additional input objects and original project-specific paths; they are **not** currently a fully automated raw-data-to-figure pipeline.

**Plotting scope:** The table-based plotting script regenerates data-based panel plots, not the exact composite artwork or typography of the published PowerPoint. For **Supplementary Fig. 9E**, it regenerates the donor commitment-index component only; the marker-expression component requires the original FAP Seurat object and `analysis/08_FAP_cluster5_vs17_commitment.R`.
