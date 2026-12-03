# Mob-ASC: human–mouse comparison and human skeletal-muscle regeneration

**Analysis code associated with Figure 8 and Supplementary Figure 9** of the Mob-ASC manuscript. This repository candidate combines the relevant original R analysis scripts recovered from the project with a small plotting workflow, panel map, and original selected panel images for comparison.

**Status: release candidate, not independently rerun.** The source script archive contains code but not the original large Seurat objects, cell-level data, or validated result CSVs. The selected scripts passed byte-integrity checks against the recovered archive, and local personal directory references were confined to environment configuration, but biological reruns and exact figure-by-figure numerical comparisons still need to be done on the original analysis computer before public release. The original November 6 figure exporter is included for provenance, not misrepresented as a standalone complete analysis.

## Repository contents

- `analysis/`: nine selected figure-related R scripts, with analytical computations preserved and local project/input paths parameterized. These generate the cross-species mappings, signatures, injury q95 analyses, adipocyte calls and cluster identity comparisons; some run broader analyses than the final ten panels because they are original validated scripts.
- `upstream/`: four additional corrected GSE306977 processing stages needed to trace the provenance of the FAP and adipocyte results. They are retained separately because they require earlier data objects and may perform additional validation analyses.
- `scripts/`: table staging, plotting from validated output tables, and one RStudio entry point.
- `reference/panels/`: ten **original panel images exported from the authors' final PowerPoint**, not fresh analysis results. These are for visual review only.
- `docs/FIGURE_CODE_MAP.csv`: exact mapping between each panel and source scripts, plus known caveats.
- `docs/SCRIPT_PROVENANCE.csv`: recovered original filenames, MD5 values, hashes of repository versions, and whether local path configuration was edited.
- `docs/LOCAL_FIGURE_INPUTS.csv`: the ten exact local result files the figure-only plot workflow needs.
- `docs/RELEASE_AUDIT.md`: version decisions, exclusions, and verification limits.
- `docs/METHODS_FOR_MANUSCRIPT.md`: concise computational methods and Code Availability wording.

## Replot from validated source tables (recommended first)

Install the R packages `ggplot2` and `ggalluvial` if necessary. Set the project paths in RStudio, **outside this repository**, to point to your existing `Human_MobASC` project directory and this extracted repository:

```r
Sys.setenv(
  MOBASC_PROJECT_ROOT = "C:/path/to/Human_MobASC",
  MOBASC_REPO_ROOT    = "C:/path/to/MobASC_Fig8_SuppFig9_GitHub_REPO"
)
source(file.path(Sys.getenv("MOBASC_REPO_ROOT"), "scripts", "run_from_project.R"))
```

This copies **ten exact output CSVs** from your existing analysis into `data/figure_source/` (ignored by Git) after an MD5 check, then draws clean versions of Fig. 8A–E, Supp. Fig. 9A–D, and the donor-level right-hand component of Supp. Fig. 9E in `local_outputs/` (also ignored). Graphical layout may differ from the final manually assembled PowerPoint. The **Supp. Fig. 9E left-hand cell-expression dotplot** requires the original full GSE306977 FAP Seurat object and `analysis/08_FAP_cluster5_vs17_commitment.R`; the aggregated donor expression table does not contain cell-detection percentages and cannot reproduce dot sizes. These limitations are intentional, not silently filled with approximate values.

The raw figure-export script from November 6 copied previously exported R panels and joined one supplementary panel; it is retained unmodified under `provenance/` and relies on an earlier review archive's `RAW_R_OUTPUTS/`, `SOURCE_TABLES/`, and `DISPLAY_COMPONENTS/` directories. This is separate from the table-based plotting script above.

## Upstream analyses (from the original individual scripts)

All analyses expect the original processed input objects and some earlier-stage files. They are **not** designed to be run as one long sequence by default. To rerun them, see the comments and source requirements at the top of each file, plus `docs/FIGURE_CODE_MAP.csv`:

1. `analysis/01_mouse_human_steady_state.R` — original human/mouse transfer, donor-balanced correlations, markers. It requires the five source RDS paths supplied through `MOBASC_MOUSE_WITHKIK_RDS`, `MOBASC_MOUSE_CCA_RDS`, `MOBASC_MOUSE_UNGRAFTED_RDS`, `MOBASC_HUMAN_MALE_RDS`, and `MOBASC_EMONT_ORIGINAL_RDS`. Run with working directory `<Human_MobASC>/Compare_HM`. The version selected is **v1.6 WINDOWS_SERIAL_GSEA**, not superseded parallel versions.
2. `analysis/02_emont_sex_inclusive_transfer.R` — the corrected v1.1 Emont sex-inclusive transfer; uses the existing `Compare_HM/MobASC_HM_CACHE_v1` objects and original human Emont RDS (configurable via `options(MobASC.original_emont_RDS=...)`).
3. `analysis/03_human_q95_and_adipogenesis.R` and `analysis/04_standardized_matched_controls.R` — matched injury/control q95 analyses, pseudobulk and stringent adipocyte-like sources, with correct same-time day-8 contralateral controls; run with `MOBASC_PROJECT_ROOT` set.
4. `analysis/05_human_ASPC_FAP_signature_bridge.R` — the corrected v2 human hASPC-signature comparison after excluding mouse LR signature genes.
5. `analysis/06_adipocyte_day0_recheck.R` and `analysis/07_adipocyte_kinetics_day0_display.R` — preserved baseline and omit day-8 contralateral **only from the plotted adipocyte timecourse** (not from matched q95 comparisons).
6. `analysis/08_FAP_cluster5_vs17_commitment.R` — v3 full-object analysis; verifies genuine full FAP object and donor-level differences; does not accept a small rescue checkpoint as a surrogate.
7. `analysis/09_human_injury_summary_figures.R` — original presentation-oriented review panels from prior validated tables.
8. `upstream/01_GSE306977_early_injury_FIX3.R` through `upstream/04_GSE306977_transient_adipogenesis_v2.R` — corrected precursor methods, full-object validation, split-layer-safe pseudobulk, and adipogenesis state analysis. Some require earlier preprocessing or source objects not included in this repository.

**Caution:** original analysis scripts refer to earlier folder layouts and some independently processed datasets not directly used in the ten final panels; do not treat successful table-level plotting as full biological reanalysis.

## Main data provenance and scientific safeguards

- Emont SAT hASPCs and day-0 ungrafted mouse ASC states for cross-species comparison; use strict 1:1 orthologues.
- GSE306977 human muscle regeneration timepoints baseline, 2 h, 2 d, 8 d, 30 d.
- GSE306977 q95 control design: **baseline for 2 h / 2 d / 30 d; matched day-8 contralateral for day-8 injury**. Do not mix the controls, even though the adipocyte *display* omits the day-8 contralateral curve.
- Relative high-scoring fractions and human ASC signatures are transcriptional associations, not human cell lineage tracing.
- Strict adipocyte-like calling criteria, original cluster numbers, source nuclei denominators and donor-balanced summaries must remain unchanged.
- The final figure numbering is **Fig. 8** and **Supplementary Fig. 9**, whereas many source script headers still refer to **Fig. 7**/**Supp. Fig. 7**; see the panel map.

## Publishing the code

1. Perform the staging/rerun checks on the original machine, compare every newly produced panel against the provided reference, and resolve differences (particularly the custom Supp. Fig. 9B and 9E assemblies).
2. Check any patient/cell metadata and third-party dataset licences before releasing original data. The local CSVs, RDS objects, and output folders are excluded by `.gitignore` by default.
3. Publish the contents of **this folder** to a new GitHub repository. Agree on a code licence with all contributors before the public release. Do **not** publish the full 157-script recovery archive or old third-party source trees.
4. Tag a manuscript-specific release (e.g. `v1.0-manuscript`) and archive it on Zenodo for a DOI; cite the GitHub repository and the DOI in the manuscript Code Availability statement.
5. Keep the existing student's/lab's mouse-only code repository separately cited. Repository ownership is not a substitute for accurate Author Contributions and applicable acknowledgments.

For concise Methods and Code Availability text, see `docs/METHODS_FOR_MANUSCRIPT.md`.
