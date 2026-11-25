library(topicmodels); library(tidytext); library(dplyr)
library(ggplot2); library(patchwork); library(ldatuning)

dtm5 <- readRDS("dtm_lda.rds")

set.seed(1234)
tuning <- FindTopicsNumber(
  dtm5,
  topics   = seq(5, 20, by = 1),
  metrics  = c("Griffiths2004","CaoJuan2009","Arun2010","Deveaud2014"),
  method   = "Gibbs",
  control  = list(seed = 1234),
  mc.cores = 6L)
saveRDS(tuning, "ldatuning.rds")

pdf("fig_ldatuning.pdf", width = 9, height = 6)
print(FindTopicsNumber_plot(tuning))
dev.off()

set.seed(1234)
lda11 <- LDA(dtm5, k = 11, method = "Gibbs",
             control = list(seed = 1234, burnin = 1000, iter = 2000, thin = 100))
saveRDS(lda11, "lda_k11.rds")

labels <- c("Energy and mobility",
            "Agriculture and water",
            "Generative AI in education",
            "Machine learning models",
            "Geospatial and urban risk",
            "AI, society and human development",
            "Healthcare",
            "Decision support and language systems",
            "Business and organisations",
            "Finance and ESG",
            "Research synthesis")

greens <- colorRampPalette(
  c("#2d5016","#4a7c1f","#6aa832","#8dc44f","#b4dc84"))(11)

topterms <- tidy(lda11, matrix = "beta") %>%
  group_by(topic) %>% slice_max(beta, n = 15) %>%
  ungroup() %>% arrange(topic, -beta)

for (i in 1:11){
  d <- topterms %>% filter(topic == i) %>% mutate(term = reorder(term, beta))
  p <- ggplot(d, aes(beta, term)) +
    geom_col(fill = greens[i]) +
    labs(title = paste0("Topic ", i, ": ", labels[i]),
         x = expression(paste("Beta probability - ", beta)), y = "Term") +
    theme_minimal(base_size = 11)
  ggsave(sprintf("fig_topic_%02d.pdf", i), p, width = 7, height = 5)
}

frex_scores <- function(beta, w = 0.5){
  logbeta <- log(beta)
  col_lse <- apply(logbeta, 2, function(x) { m <- max(x); m + log(sum(exp(x - m))) })
  excl <- t(t(logbeta) - col_lse)
  fr <- apply(logbeta, 1, rank) / ncol(logbeta)
  ex <- apply(excl,   1, rank) / ncol(logbeta)
  1 / (w/ex + (1-w)/fr)
}

beta <- exp(lda11@beta); colnames(beta) <- lda11@terms
fx <- frex_scores(beta)

drop <- c("matter","part","just","take","might","certain","upon","editor",
          "manual","incorporates","introduces","introduce","reserves",
          "academicians","distributing","print","expressly","copying",
          "permission","drive","conscious","now","live","bring","call",
          "solve","seen","appropriate","looks","everyone","light","working")

frex_df <- do.call(rbind, lapply(1:11, function(i){
  ord <- order(fx[, i], decreasing = TRUE)
  ord <- ord[!colnames(beta)[ord] %in% drop][1:15]
  data.frame(topic = i, term = colnames(beta)[ord], score = fx[ord, i])
}))

plots <- lapply(1:11, function(i){
  d <- subset(frex_df, topic == i)
  d$term <- factor(d$term, levels = rev(d$term))
  ggplot(d, aes(score, term)) +
    geom_col(fill = greens[i]) +
    labs(title = paste0(i, ". ", labels[i]), x = NULL, y = NULL) +
    theme_minimal(base_size = 7) +
    theme(plot.title = element_text(size = 7.5, face = "bold"),
          axis.text  = element_text(size = 5.5))
})

p <- wrap_plots(plots, ncol = 3) +
  plot_annotation(
    title   = "Top 15 terms by FREX score",
    caption = paste("Generic connectives and residual editorial terms were",
                    "excluded from the ranking.\nSource: Web of Science and",
                    "Scopus databases. Authors' calculations."))
ggsave("fig_frex_grid.pdf", p, width = 9, height = 13)

for (i in 1:11){
  cat(i, ". ", labels[i], " & ",
      paste(subset(frex_df, topic == i)$term, collapse = ", "),
      " \\\\\n", sep = "")
}

writeLines(capture.output(sessionInfo()), "sessionInfo_lda.txt")
