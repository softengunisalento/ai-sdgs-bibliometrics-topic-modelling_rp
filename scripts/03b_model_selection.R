library(topicmodels); library(tidytext); library(dplyr); library(stm)

dtm5  <- readRDS("dtm_lda.rds")
lda11 <- readRDS("lda_k11.rds")
dim(dtm5)

set.seed(1234)
lda7 <- LDA(dtm5, k = 7, method = "Gibbs",
            control = list(seed = 1234, burnin = 1000, iter = 2000, thin = 100))
saveRDS(lda7, "lda_k7.rds")

top_terms <- function(model, n = 12){
  tidy(model, matrix = "beta") %>%
    group_by(topic) %>%
    slice_max(beta, n = n, with_ties = FALSE) %>%
    summarise(terms = paste(term, collapse = ", "), .groups = "drop")
}

tt7  <- top_terms(lda7)
tt11 <- top_terms(lda11)

cat("\n===== K = 7 =====\n")
for (i in 1:7)  cat(i, ":", tt7$terms[i],  "\n\n")
cat("\n===== K = 11 =====\n")
for (i in 1:11) cat(i, ":", tt11$terms[i], "\n\n")

out <- readCorpus(dtm5, type = "slam")
set.seed(1234)
ks <- searchK(out$documents, out$vocab, K = c(7, 9, 11, 13, 15),
              data = NULL, init.type = "Spectral", verbose = TRUE)

res <- as.data.frame(lapply(ks$results[, c("K", "semcoh", "exclus", "heldout")],
                            unlist))
print(res)
write.csv(res, "searchK_results.csv", row.names = FALSE)

pdf("fig_searchK.pdf", width = 9, height = 6)
plot(ks)
dev.off()
