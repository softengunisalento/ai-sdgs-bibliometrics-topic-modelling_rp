M   <- readRDS("corpus_clean.rds")
Mab <- readRDS("corpus_abstracts.rds")

is_wos <- grepl("^WOS:", M$UT)

ids <- data.frame(
  source = ifelse(is_wos, "Web of Science", "Scopus"),
  id     = ifelse(is_wos, M$UT, tolower(M$UT)),
  doi    = ifelse(is.na(M$DI) | M$DI == "", NA, tolower(M$DI)),
  year   = M$PY,
  in_topic_modelling = M$UT %in% Mab$UT
)

table(ids$source)
sum(ids$in_topic_modelling)

write.csv(ids, "document_identifiers.csv", row.names = FALSE, na = "")
