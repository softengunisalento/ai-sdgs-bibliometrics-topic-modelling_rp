library(dplyr)

load("Bibliometrix-Export-File-2026-09-09.RData")

M$PY <- as.numeric(M$PY)
M <- M[!is.na(M$PY) & M$PY <= 2026, ]
stopifnot(nrow(M) == 5240)
print(table(M$PY))

nz  <- function(x) ifelse(is.na(x), "", x)
txt <- tolower(paste(nz(M$TI), nz(M$AB), nz(M$DE)))

fam <- list(
  "AI techniques" = c(
    "Machine learning"                = "machine[- ]learning|\\bai ?[/-] ?ml\\b",
    "Deep learning / neural networks" = "deep[- ]learning|neural[- ]networks?|\\bcnns?\\b|\\blstm\\b",
    "Generative AI / ChatGPT"         = "generative ai\\b|generative artificial intelligence|\\bgen[- ]?ai\\b|chat ?gpt",
    "Large language models"           = "large[- ]language[- ]models?|\\bllms?\\b|\\bgpt[- ]?[0-9]|generative pre-?trained transformer|foundation models?",
    "Natural language processing"     = "natural[- ]language[- ]processing|\\bnlp\\b",
    "Computer vision"                 = "computer[- ]vision|image recognition|object detection",
    "Agentic AI / AI agents"          = "agentic|\\bai agents?\\b"
  ),
  "Complementary digital technologies" = c(
    "Internet of things" = "internet[- ]of[- ]things|\\bi?iot\\b",
    "Blockchain"         = "blockchain",
    "Big data"           = "big[- ]data",
    "Digital twin"       = "digital[- ]twins?",
    "Remote sensing"     = "remote[- ]sensing"
  )
)

years <- 2023:2026

res <- do.call(rbind, lapply(names(fam), function(g){
  r <- do.call(rbind, lapply(names(fam[[g]]), function(k){
    hit <- grepl(fam[[g]][[k]], txt, perl = TRUE)
    out <- data.frame(Group = g, Technology = k, N = sum(hit), pct = 100 * mean(hit))
    for (y in years){
      out[[paste0("n_",   y)]] <- sum(hit[M$PY == y])
      out[[paste0("pct_", y)]] <- 100 * mean(hit[M$PY == y])
    }
    out
  }))
  r[order(-r$N), ]
}))

print(res %>% mutate(across(where(is.numeric), ~ round(.x, 1))), row.names = FALSE)
write.csv(res, "technologies.csv", row.names = FALSE)

fmt <- function(x) formatC(x, format = "f", digits = 1)
latex <- c()
for (g in names(fam)){
  latex <- c(latex, paste0("\\multicolumn{7}{@{}l}{\\textit{", g, "}} \\\\"))
  r <- res[res$Group == g, ]
  latex <- c(latex, with(r, paste0(
    Technology, " & ", trimws(format(N, big.mark = ",")), " & ", fmt(pct), " & ",
    fmt(pct_2023), " & ", fmt(pct_2024), " & ", fmt(pct_2025), " & ", fmt(pct_2026), " \\\\")))
}
writeLines(latex, "technologies_latex.txt")
cat(latex, sep = "\n")

for (g in names(fam)) cat(paste0(g, " | ", names(fam[[g]]), ": ", fam[[g]]), sep = "\n")

writeLines(capture.output(sessionInfo()), "sessionInfo_tech.txt")
