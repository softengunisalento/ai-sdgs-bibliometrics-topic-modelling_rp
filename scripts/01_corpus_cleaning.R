library(bibliometrix); library(dplyr); library(stringr)

load("Bibliometrix-Export-File-2026-09-09.RData")

M <- M[!is.na(M$PY) & M$PY >= 2023 & M$PY <= 2026, ]
nrow(M)

M$DT2 <- toupper(trimws(M$DT))
M$DT2 <- trimws(sub(";.*$", "", M$DT2))
M$DT2[M$DT2 %in% c("CONFERENCE PAPER","PROCEEDINGS PAPER")] <- "CONFERENCE PAPER"
M$DT2[M$DT2 %in% c("EDITORIAL","EDITORIAL MATERIAL")] <- "EDITORIAL"

M$SO <- trimws(M$SO)
M$SO <- sub("\\s*\\(SWITZERLAND\\)$", "", M$SO)
M$SO <- sub("^LECTURE NOTES IN COMPUTER SCIENCE \\(INCLUDING.*",
            "LECTURE NOTES IN COMPUTER SCIENCE", M$SO)

norm <- function(x){
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- tolower(x)
  x <- gsub("[\u2018\u2019\u201c\u201d]", "", x)
  x <- gsub("\\s+", " ", x)
  trimws(x)
}

map <- read.csv("thesaurus_map.csv", stringsAsFactors = FALSE)
top <- read.csv("terms_for_removal_review.csv", stringsAsFactors = FALSE)
remove_list <- top$term[top$remove == 1]

clean_de <- function(s){
  if (is.na(s) || s == "") return("")
  t <- norm(unlist(strsplit(s, ";")))
  t <- ifelse(t %in% map$variant, map$canonical[match(t, map$variant)], t)
  t <- t[!(t %in% remove_list) & t != ""]
  paste(unique(t), collapse = ";")
}

M$DE <- vapply(M$DE, clean_de, character(1), USE.NAMES = FALSE)
sum(M$DE == "")

saveRDS(M, "corpus_clean.rds")
save(M, file = "corpus_clean.RData")
