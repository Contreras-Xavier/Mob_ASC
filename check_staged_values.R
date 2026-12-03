# Cross-check selected data values against the manuscript's final Figure 8/Supp. 9.
local({
  repo <- Sys.getenv("MOBASC_REPO_ROOT", "")
  if(!nzchar(repo)||!dir.exists(repo)) stop("MOBASC_REPO_ROOT must point to the GitHub repository")
  readtab <- function(n) utils::read.csv(file.path(repo,"data","figure_source",n),stringsAsFactors=FALSE,check.names=FALSE)
  e <- readtab("Fig8_E_Supp9_D_adipocyte_pooled.csv")
  tp <- c("Baseline","2h","2d","8d","30d")
  z <- e[match(tp,e$timepoint),]
  if(anyNA(z$timepoint)) stop("Missing required adipocyte timepoint")
  seen <- paste(z$cluster17_stringent_n,z$cluster17_n,sep="/")
  expected <- c("9/76","6/70","10/62","11/59","9/140")
  if (!identical(as.character(seen),expected))
    warning("Final Supp. Fig. 9D displayed counts differ: ",paste(seen,collapse=", ")," vs ",paste(expected,collapse=", "))
  b <- readtab("Fig8_B_ungrafted_cluster_spearman.csv")
  if(!"mouse_cluster"%in%names(b)) names(b)[1] <- "mouse_cluster"
  ref <- rbind(
    `Fgf10+`=c(.12,-.09,.05,-.02),
    `Lgr5+`=c(-.01,-.05,.04,.02),
    `Limch1+`=c(-.13,.18,-.13,.08),
    `Vit+`=c(.07,-.08,.08,-.10)
  )
  colnames(ref) <- c("hASPC1","hASPC2","hASPC4","hASPC5")
  if (all(rownames(ref)%in%b$mouse_cluster) && all(colnames(ref)%in%names(b))) {
    values <- as.matrix(b[match(rownames(ref),b$mouse_cluster),colnames(ref),drop=FALSE])
    storage.mode(values) <- "numeric"
    if(any(abs(values-ref)>.025,na.rm=TRUE))
      warning("The correlation matrix does not match the two-decimal values shown in final Fig. 8B; check source version.")
  } else warning("Fig. 8B source is missing expected 4x4 states")
  q <- readtab("Fig8_C_Supp9_C_patient_q95.csv")
  q <- q[q$dataset=="GSE306977",,drop=FALSE]
  if(!all(c("GSE306977_2h","GSE306977_2d","GSE306977_8d","GSE306977_30d")%in%q$comparison_key))
    stop("Human q95 paired-control table is missing one or more requested comparisons")
  if(!all(q$control_label[q$comparison_key=="GSE306977_8d"]=="8d_control"))
    stop("Day-8 q95 controls must be same-time contralateral!")
  if(!all(q$control_label[q$comparison_key!="GSE306977_8d"]=="Baseline"))
    stop("2h/2d/30d controls must be patient-matched baseline!")
  message("Finished checks: input identity, time points, controls, cluster-17 and Spearman reference values.")
})
