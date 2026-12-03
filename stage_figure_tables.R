# Stage the specific previously generated result tables used for publication figures.
# The staged files remain local and are intentionally excluded by .gitignore.
local({
  project <- Sys.getenv("MOBASC_PROJECT_ROOT", "")
  if (!nzchar(project) || !dir.exists(project))
    stop("Set MOBASC_PROJECT_ROOT to the original Human_MobASC project directory before running.")
  project <- normalizePath(project, winslash="/", mustWork=TRUE)
  repo <- Sys.getenv("MOBASC_REPO_ROOT", "")
  if (!nzchar(repo) || !dir.exists(repo))
    stop("Set MOBASC_REPO_ROOT to the extracted GitHub repository directory.")
  repo <- normalizePath(repo, winslash="/", mustWork=TRUE)
  manifest <- utils::read.csv(file.path(repo,"docs","LOCAL_FIGURE_INPUTS.csv"),
                              stringsAsFactors=FALSE,check.names=FALSE)
  target <- file.path(repo,"data","figure_source")
  dir.create(target,recursive=TRUE,showWarnings=FALSE)
  missing <- character()
  report <- list()
  for (i in seq_len(nrow(manifest))) {
    src <- file.path(project,manifest$expected_project_relative_path[i])
    dst <- file.path(target,manifest$staged_filename[i])
    if (!file.exists(src)) {
      message("MISSING: ",manifest$expected_project_relative_path[i])
      missing <- c(missing,manifest$expected_project_relative_path[i])
      next
    }
    if (!file.copy(src,dst,overwrite=TRUE)) stop("Copy failed: ", src)
    identical_md5 <- identical(unname(tools::md5sum(src)),unname(tools::md5sum(dst)))
    if (!identical_md5) stop("Checksum mismatch: ",src)
    report[[length(report)+1L]] <- data.frame(
      filename=basename(dst),bytes=file.info(dst)$size,
      md5=unname(tools::md5sum(dst)),stringsAsFactors=FALSE)
  }
  if(length(report)) utils::write.csv(do.call(rbind,report),
     file.path(target,"STAGING_MANIFEST.csv"),row.names=FALSE)
  if(length(missing)) stop(length(missing)," source files not found. See MISSING messages above. ",
    "Run the corresponding original analysis scripts if outputs were never generated.")
  message("Staged ",length(report)," checked source tables in ",target)
})
