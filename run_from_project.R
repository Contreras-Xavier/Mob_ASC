# Run from RStudio after extracting this repository and setting the two paths.
# Sys.setenv(MOBASC_PROJECT_ROOT="C:/.../Human_MobASC", MOBASC_REPO_ROOT="C:/.../MobASC_Fig8_SuppFig9_GitHub_REPO")
# source(file.path(Sys.getenv("MOBASC_REPO_ROOT"),"scripts","run_from_project.R"))
source(file.path(Sys.getenv("MOBASC_REPO_ROOT"),"scripts","stage_figure_tables.R"),local=TRUE)
source(file.path(Sys.getenv("MOBASC_REPO_ROOT"),"scripts","check_staged_values.R"),local=TRUE)
source(file.path(Sys.getenv("MOBASC_REPO_ROOT"),"scripts","plot_panels_from_tables.R"),local=TRUE)
