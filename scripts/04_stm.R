library(stm); library(ggplot2); library(RColorBrewer)

dtm5 <- readRDS("dtm_lda.rds")
Mab  <- readRDS("corpus_abstracts.rds")

Mab$dtype <- "other"
Mab$dtype[Mab$DT2 == "ARTICLE"] <- "article"
Mab$dtype[Mab$DT2 == "REVIEW"]  <- "review"
Mab$dtype[Mab$DT2 %in% c("CONFERENCE PAPER","CONFERENCE REVIEW")] <- "conference"
Mab$dtype[Mab$DT2 %in% c("BOOK","BOOK CHAPTER")] <- "book"
Mab$dtype <- factor(Mab$dtype,
                    levels = c("article","review","conference","book","other"))
table(Mab$dtype)

out  <- readCorpus(dtm5, type = "slam")
meta <- data.frame(year = as.numeric(Mab$PY), dtype = Mab$dtype)
prep <- prepDocuments(out$documents, out$vocab, meta, lower.thresh = 0)
stopifnot(length(prep$documents) == nrow(prep$meta))

set.seed(1234)
stm11 <- stm(documents = prep$documents, vocab = prep$vocab, K = 11,
             prevalence = ~ year + dtype, data = prep$meta,
             init.type = "Spectral", verbose = TRUE)
saveRDS(stm11, "stm_k11.rds")

stm_labels <- c("Business and supply chains",
                "Machine learning and explainable AI",
                "Smart cities and energy systems",
                "Research synthesis",
                "Health and clinical NLP",
                "Geospatial and environmental risk",
                "Agriculture, food and water",
                "Energy transition and carbon economics",
                "Generative AI in education",
                "Technology acceptance",
                "Governance, finance and equity")

labelTopics(stm11, n = 12)

prep_eff <- estimateEffect(1:11 ~ year + dtype, stm11,
                           meta = prep$meta, uncertainty = "Global")
summary(prep_eff, topics = 1:11)

tab <- do.call(rbind, lapply(1:11, function(i){
  s <- summary(prep_eff, topics = i)$tables[[1]]
  data.frame(topic = i, label = stm_labels[i],
             est = s["year","Estimate"], se = s["year","Std. Error"],
             p   = s["year","Pr(>|t|)"])
}))
tab$sig <- ifelse(tab$p < .001,"***", ifelse(tab$p < .01,"**",
                                             ifelse(tab$p < .05,"*","")))
print(tab[order(-tab$est), ])

lt <- labelTopics(stm11, n = 6)
custom <- paste0(stm_labels, ": ", apply(lt$prob, 1, paste, collapse = ", "))

pdf("fig_stm_summary.pdf", width = 12, height = 6)
plot(stm11, type = "summary", n = 6, custom.labels = custom,
     main = "Top terms and expected topic proportions (STM, K = 11)",
     xlim = c(0, 0.3), text.cex = 0.55)
dev.off()

get_trend <- function(i){
  e <- plot.estimateEffect(prep_eff, covariate = "year", topics = i,
                           model = stm11, method = "continuous",
                           printlegend = FALSE, ci.level = .95)
  data.frame(topic = i, year = e$x, est = e$means[[1]],
             lo = e$ci[[1]][1, ], hi = e$ci[[1]][2, ])
}

pdf(NULL)
trend <- do.call(rbind, lapply(1:11, get_trend))
dev.off()
trend$label <- factor(stm_labels[trend$topic], levels = stm_labels)

plot_group <- function(ids, file){
  d   <- subset(trend, topic %in% ids)
  pal <- brewer.pal(8, "Dark2")[1:length(ids)]
  p <- ggplot(d, aes(year, est, colour = label, fill = label)) +
    geom_ribbon(aes(ymin = lo, ymax = hi), alpha = .12, colour = NA) +
    geom_line(linewidth = 1) +
    scale_colour_manual(values = pal) +
    scale_fill_manual(values = pal) +
    scale_x_continuous(breaks = 2023:2026) +
    scale_y_continuous(limits = c(0.02, 0.17)) +
    labs(x = "Publication year", y = "Expected topic proportion",
         colour = NULL, fill = NULL) +
    theme_minimal(base_size = 10) +
    theme(legend.position = "bottom", legend.text = element_text(size = 7)) +
    guides(colour = guide_legend(ncol = 2))
  ggsave(file, p, width = 7.5, height = 5.5)
}

plot_group(c(2,8,9,10), "fig_stm_growing.pdf")
plot_group(c(1,5,6,11), "fig_stm_declining.pdf")
plot_group(c(3,4,7),    "fig_stm_stable.pdf")

writeLines(capture.output(sessionInfo()), "sessionInfo_stm.txt")
