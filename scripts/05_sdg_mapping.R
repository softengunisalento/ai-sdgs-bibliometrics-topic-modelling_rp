library(topicmodels)

Mab   <- readRDS("corpus_abstracts.rds")
lda11 <- readRDS("lda_k11.rds")

labels <- c("Energy and mobility", "Agriculture and water",
            "Generative AI in education", "Machine learning models",
            "Geospatial and urban risk", "AI, society and human development",
            "Healthcare", "Decision support and language systems",
            "Business and organisations", "Finance and ESG",
            "Research synthesis")

txt <- toupper(paste(Mab$TI, Mab$AB, Mab$DE))
sdg_num <- sapply(1:17, function(n){
  grepl(paste0("\\bSDGS?\\s*-?\\s*", n, "\\b|\\bGOAL\\s*", n, "\\b"), txt)
})
colnames(sdg_num) <- paste0("SDG", 1:17)
any_sdg <- rowSums(sdg_num) > 0

mean(any_sdg)
colSums(sdg_num)

assign <- apply(posterior(lda11)$topics, 1, which.max)

round(tapply(any_sdg, assign, mean), 3)

sdg_by_topic <- t(sapply(1:11, function(k) colSums(sdg_num[assign == k, ])))
rownames(sdg_by_topic) <- labels
sdg_by_topic
