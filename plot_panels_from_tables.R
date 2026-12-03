# Generate data-equivalent plot panels from the previously validated result tables.
# PowerPoint layout, typography, and panel assembly are not reproduced pixel for pixel.
# The original main and supplementary panel images are in reference/panels.
local({
  req <- c("ggplot2","ggalluvial")
  missing <- req[!vapply(req, requireNamespace, logical(1), quietly=TRUE)]
  if(length(missing)) stop("Required R packages: ",paste(missing,collapse=", "))
  repo <- Sys.getenv("MOBASC_REPO_ROOT", "")
  if(!nzchar(repo) || !dir.exists(repo)) stop("Set MOBASC_REPO_ROOT first.")
  inp <- file.path(repo,"data","figure_source")
  out <- file.path(repo,"local_outputs")
  dir.create(out,recursive=TRUE,showWarnings=FALSE)
  readtab <- function(n) {
    p <- file.path(inp,n)
    if(!file.exists(p)) stop("Missing staged input: ",n,". Run scripts/stage_figure_tables.R first.")
    utils::read.csv(p, stringsAsFactors=FALSE,check.names=FALSE)
  }
  need <- function(d,fields,title) {
    miss <- setdiff(fields,names(d))
    if(length(miss)) stop(title," lacks columns: ",paste(miss,collapse=", "))
    invisible(d)
  }
  save <- function(p,n,w=8,h=5) {
    ggplot2::ggsave(file.path(out,paste0(n,".pdf")),p,width=w,height=h,limitsize=FALSE)
    ggplot2::ggsave(file.path(out,paste0(n,".png")),p,width=w,height=h,dpi=300,limitsize=FALSE)
    message("Wrote ",n)
  }
  tp <- c("Baseline","2h","2d","8d","30d")
  labels <- c("Day 0","2 h","2 d","8 d","30 d")
  base <- ggplot2::theme_classic(base_size=12)
  # Fig. 8A: male human-query label transfer (mouse reference).
  a <- readtab("Fig8_A_ungrafted_human_to_mouse_flows.csv")
  need(a,c("mouse","human","Freq"),"Fig8A")
  a$human <- factor(a$human,levels=c("hASPC1","hASPC2","hASPC4","hASPC5"))
  a$mouse <- factor(a$mouse,levels=c("Fgf10+","Lgr5+","Limch1+","Vit+"))
  a <- a[is.finite(a$Freq)&a$Freq>0&!is.na(a$human)&!is.na(a$mouse),,drop=FALSE]
  if(!nrow(a)) stop("Fig8A contains no valid flows")
  p <- ggplot2::ggplot(a,ggplot2::aes(y=Freq,axis1=human,axis2=mouse))+
    ggalluvial::geom_alluvium(ggplot2::aes(fill=human),width=.10,alpha=.85)+
    ggalluvial::geom_stratum(width=.10,fill="grey95",colour="grey40")+
    ggalluvial::stat_stratum(geom="text",mapping=ggplot2::aes(label=ggplot2::after_stat(stratum)),size=3)+
    ggplot2::scale_x_discrete(limits=c("Human Emont male SAT","Mouse ungrafted D0"))+
    ggplot2::labs(x=NULL,y="Number of human query cells")+base+
    ggplot2::theme(legend.position="none")
  save(p,"Fig8_A_male_label_transfer",8,6)
  # Fig. 8B: donor-balanced cluster-specific Spearman correlations.
  b <- readtab("Fig8_B_ungrafted_cluster_spearman.csv")
  mousecol <- if("mouse_cluster"%in%names(b)) "mouse_cluster" else names(b)[1]
  names(b)[names(b)==mousecol] <- "mouse_cluster"
  human <- intersect(names(b),c("hASPC1","hASPC2","hASPC4","hASPC5"))
  if(length(human)!=4L) stop("Fig8B must have hASPC1/2/4/5 correlation columns")
  b <- b[b$mouse_cluster %in% c("Fgf10+","Lgr5+","Limch1+","Vit+"),,drop=FALSE]
  if(nrow(b)!=4) stop("Fig8B should contain exactly four mouse states")
  bd <- do.call(rbind,lapply(human,function(g) data.frame(mouse=b$mouse_cluster,human=g,rho=as.numeric(b[[g]]))))
  bd$mouse <- factor(bd$mouse,levels=rev(c("Fgf10+","Lgr5+","Limch1+","Vit+")))
  bd$human <- factor(bd$human,levels=human)
  p <- ggplot2::ggplot(bd,ggplot2::aes(human,mouse,fill=rho))+
    ggplot2::geom_tile(colour="white",linewidth=.7)+
    ggplot2::geom_text(ggplot2::aes(label=sprintf("%.2f",rho)),size=3.5)+
    ggplot2::scale_fill_gradient2(low="#4875AB",mid="white",high="#C64A3C",midpoint=0)+
    ggplot2::labs(x="Human Emont male SAT",y="Mouse ungrafted D0",fill="Spearman rho")+
    ggplot2::theme_minimal(base_size=11)+ggplot2::theme(panel.grid=ggplot2::element_blank())
  save(p,"Fig8_B_donor_balanced_correlation",7,5)
  # Fig. 8C / Supp. Fig. 9C: subject-paired control-specific q95 fractions.
  q <- readtab("Fig8_C_Supp9_C_patient_q95.csv")
  need(q,c("dataset","comparison_key","subject","control_pct","target_pct"),"Q95")
  q <- q[q$dataset=="GSE306977",,drop=FALSE]
  time_labels <- c(GSE306977_2h="2 h",GSE306977_2d="2 d",GSE306977_8d="8 d",GSE306977_30d="30 d")
  q <- q[q$comparison_key %in% names(time_labels),,drop=FALSE]
  q$time <- factor(time_labels[q$comparison_key],levels=unname(time_labels))
  if(nrow(q)<10L || length(unique(q$time))!=4L) stop("Insufficient matched q95 comparisons")
  q$delta_pp <- q$target_pct-q$control_pct
  med <- stats::aggregate(delta_pp~time,q,stats::median,na.rm=TRUE)
  p <- ggplot2::ggplot(med,ggplot2::aes(x=time,y=delta_pp,group=1))+
    ggplot2::geom_hline(yintercept=0,colour="grey50")+
    ggplot2::geom_line(linewidth=1.2,colour="#287CB2")+
    ggplot2::geom_point(size=3,colour="#287CB2")+
    ggplot2::labs(x="Time after injury",y="Median paired change in q95-high FAPs (percentage points)")+base
  save(p,"Fig8_C_MobASC_signature_q95_kinetics",7,4.8)
  qlong <- rbind(data.frame(subject=q$subject,time=q$time,side="Matched control",pct=q$control_pct),
                 data.frame(subject=q$subject,time=q$time,side="Injury",pct=q$target_pct))
  qlong$side <- factor(qlong$side,levels=c("Matched control","Injury"))
  p <- ggplot2::ggplot(qlong,ggplot2::aes(side,pct,group=subject))+
    ggplot2::geom_line(colour="grey55",linewidth=.5)+
    ggplot2::geom_point(size=2.2)+ggplot2::facet_wrap(~time,nrow=1)+
    ggplot2::geom_hline(yintercept=5,linetype=2,colour="grey70")+
    ggplot2::labs(x=NULL,y="FAPs above matched-control q95 (%)")+base
  save(p,"SuppFig9_C_matched_control_patient_trajectories",13,4.5)
  # Fig. 8D: Emont hASPC signatures excluding LRall classifier genes.
  d <- readtab("Fig8_D_hASPC_signature_deltas.csv")
  need(d,c("timepoint","signature","delta_high_minus_low"),"Fig8D")
  d <- d[as.character(d$timepoint)%in%c("2d","8d"),,drop=FALSE]
  d <- d[grepl("hASPC[1245]",d$signature),,drop=FALSE]
  if(!nrow(d)) stop("Fig8D has no 2d / 8d human hASPC signature deltas")
  bars <- stats::aggregate(delta_high_minus_low~timepoint+signature,d,stats::median,na.rm=TRUE)
  bars$timepoint <- factor(bars$timepoint,levels=c("2d","8d"),labels=c("2 d","8 d"))
  p <- ggplot2::ggplot(bars,ggplot2::aes(signature,delta_high_minus_low,fill=timepoint))+
    ggplot2::geom_hline(yintercept=0,colour="grey60")+
    ggplot2::geom_col(position=ggplot2::position_dodge(width=.8),width=.7)+
    ggplot2::labs(x=NULL,y="Median donor-level hASPC signature delta",fill=NULL)+base
  save(p,"Fig8_D_hASPC_identity_of_high_FAPs",8,5)
  # Fig. 8E / Supp. Fig. 9D: stringent adipocyte-like nuclei kinetics.
  e <- readtab("Fig8_E_Supp9_D_adipocyte_pooled.csv")
  need(e,c("timepoint","stringent_pct_all","stringent_within17_pct", "cluster17_stringent_n","cluster17_n"),"Adipocyte kinetics")
  e <- e[e$timepoint%in%tp,,drop=FALSE]
  e$timepoint <- factor(e$timepoint,levels=tp,labels=labels)
  e <- e[order(e$timepoint),,drop=FALSE]
  if(nrow(e)!=5L) stop("Adipocyte source must cover baseline 2h 2d 8d 30d exactly once")
  p <- ggplot2::ggplot(e,ggplot2::aes(timepoint,stringent_pct_all,group=1))+
    ggplot2::geom_line(linewidth=1.2,colour="#287CB2")+
    ggplot2::geom_point(size=3,colour="#287CB2")+
    ggplot2::labs(x="Time after injury",y="Stringent adipocyte-like nuclei (% of all nuclei)")+base
  save(p,"Fig8_E_global_adipocyte_kinetics",8,5)
  actual <- paste(e$cluster17_stringent_n,e$cluster17_n,sep="/")
  expect <- c("9/76","6/70","10/62","11/59","9/140")
  if(!identical(as.character(actual),expect)) warning("Cluster-17 counts differ from the final manuscript panel: ",paste(actual,collapse=", "))
  p <- ggplot2::ggplot(e,ggplot2::aes(timepoint,stringent_within17_pct,group=1))+
    ggplot2::geom_line(linewidth=1.1,colour="black")+
    ggplot2::geom_point(size=3)+
    ggplot2::geom_text(ggplot2::aes(label=paste(cluster17_stringent_n,cluster17_n,sep="/")),vjust=-.9,size=3.5)+
    ggplot2::labs(x="Time after injury",y="Stringent adipocyte-like nuclei within cluster 17 (%)")+base
  save(p,"SuppFig9_D_cluster17_adipocyte_kinetics",8,5)
  # Supp. Fig. 9A: female-only Emont transfer, including hASPC3/6.
  f <- readtab("Supp9_A_female_mouse_assignment.csv")
  need(f,c("sex","hASPC","mouse_state","n"),"Supp9A")
  f <- f[f$sex=="Female",,drop=FALSE]
  if(!nrow(f)) stop("No female assignment rows")
  f$hASPC <- factor(f$hASPC,levels=paste0("hASPC",1:6))
  f$mouse_state <- factor(f$mouse_state,levels=c("Fgf10+","Lgr5+","Limch1+","Vit+"))
  p <- ggplot2::ggplot(f,ggplot2::aes(y=n,axis1=hASPC,axis2=mouse_state))+
    ggalluvial::geom_alluvium(ggplot2::aes(fill=mouse_state),width=.08,alpha=.88)+
    ggalluvial::geom_stratum(width=.1,colour="grey40",fill="grey95")+
    ggalluvial::stat_stratum(geom="text",mapping=ggplot2::aes(label=ggplot2::after_stat(stratum)),size=3)+
    ggplot2::scale_x_discrete(limits=c("Emont female SAT","Mouse D0 ASC"))+
    ggplot2::labs(x=NULL,y="Number of female query cells")+base+
    ggplot2::theme(legend.position="none")
  save(p,"SuppFig9_A_female_transfer",7.3,5.5)
  # Supp. Fig. 9B: normalized within-gene marker dotplot; raw values from the original cross-species pipeline.
  markers <- c("PDGFRA","DCN","DPP4","PI16","PROCR","LIMCH1","SEMA3C","CREB5","PCSK6","EFHD1","CD9","CTHRC1","COL1A1","PPARG","ICAM1")
  mark <- function(filename,study,clusters) {
    z <- readtab(filename)
    need(z,c("gene","cluster","avg_CPM","pct"),study)
    z$gene <- toupper(as.character(z$gene))
    z <- z[z$cluster%in%clusters & z$gene%in%markers,,drop=FALSE]
    if (length(unique(z$gene)) < 10L) stop("Too few conserved marker genes in ",study,"; verify orthologue symbols")
    z$study <- study
    z$expr <- log1p(as.numeric(z$avg_CPM))
    z$pct <- 100*as.numeric(z$pct)
    z
  }
  m <- mark("Supp9_B_mouse_cluster_markers.csv","Mouse ungrafted D0",c("Fgf10+","Lgr5+","Limch1+","Vit+"))
  h <- mark("Supp9_B_human_cluster_markers.csv","Emont male SAT",c("hASPC1","hASPC2","hASPC4","hASPC5"))
  mh <- rbind(m,h)
  mh$zg <- ave(mh$expr,interaction(mh$study,mh$gene),FUN=function(x) {s <- stats::sd(x);if(!is.finite(s)||s==0) rep(0,length(x)) else (x-mean(x))/s})
  mh$gene <- factor(mh$gene,levels=rev(markers))
  mh$cluster <- factor(mh$cluster,levels=c("Fgf10+","Lgr5+","Limch1+","Vit+","hASPC1","hASPC2","hASPC4","hASPC5"))
  p <- ggplot2::ggplot(mh,ggplot2::aes(cluster,gene,size=pct,colour=zg))+
    ggplot2::geom_point()+ggplot2::facet_grid(.~study,scales="free_x",space="free_x")+
    ggplot2::scale_colour_gradient2(low="#39739F",mid="white",high="#BA3E46",midpoint=0)+
    ggplot2::scale_size_area(max_size=7)+
    ggplot2::labs(x=NULL,y=NULL,size="Percent expressed",colour="Within-study gene z")+base+
    ggplot2::theme(axis.text.x=ggplot2::element_text(angle=50,hjust=1))
  save(p,"SuppFig9_B_cross_species_marker_dotplot",11,6)
  # Supp. Fig. 9E right-hand component: donor-paired commitment index.
  cs <- readtab("Supp9_E_donor_commitment.csv")
  need(cs,c("patient","cluster","CommitmentIndex"),"Supp9E")
  cs <- cs[as.character(cs$cluster)%in%c("5","17"),,drop=FALSE]
  cs$cluster <- factor(as.character(cs$cluster),levels=c("17","5"))
  p <- ggplot2::ggplot(cs,ggplot2::aes(cluster,CommitmentIndex,group=patient))+
    ggplot2::geom_line(colour="grey60",alpha=.7)+ggplot2::geom_point(size=2.5)+
    ggplot2::labs(x="FAP cluster",y="Donor median commitment index")+base
  save(p,"SuppFig9_E_commitment_index_component",5,5)
  message("Finished. The exact Supp. Fig. 9E left-hand cell-expression dotplot requires the original full FAP Seurat object and analysis/08_FAP_cluster5_vs17_commitment.R; the table-only component is not a substitute.")
})
