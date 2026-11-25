library(tm); library(slam); library(wordcloud)

M <- readRDS("corpus_clean.rds")

keep <- !is.na(M$AB) & nchar(M$AB) >= 100 &
  !grepl("no abstract", M$AB, ignore.case = TRUE)
Mab <- M[keep, ]
nrow(Mab)

clean <- function(x){
  x <- iconv(x, to = "ASCII//TRANSLIT", sub = " ")
  x <- tolower(x)
  x <- gsub("[^a-z ]", " ", x)
  gsub("\\s+", " ", x)
}
txt <- clean(Mab$AB)

generic <- c("sustainable", "development", "study", "studies", "goal", "goals",
             "research", "sustainability", "intelligence", "artificial", "technology",
             "technologies", "based", "can", "also", "using", "use", "used",
             "paper", "article", "literature", "review", "reviews", "including",
             "findings", "results", "result", "approach", "sdg", "sdgs", "chapter",
             "book", "volume", "section", "challenges", "challenge", "future",
             "potential", "role", "impact", "driven", "purpose", "originality",
             "methodology", "conclusion", "conclusions", "elsevier", "springer",
             "wiley", "mdpi", "author", "authors", "rights", "reserved", "copyright",
             "license", "abstract")

generic2 <- c("united", "nations", "key", "significant", "across", "time")

generic3 <- c("however", "will", "well", "within", "among", "like", "one",
              "two", "various", "new", "need", "needs", "long", "high", "higher",
              "low", "real", "current", "related", "particularly", "significantly",
              "provides", "provide", "provided", "presents", "present", "offers",
              "offer", "explores", "explore", "examines", "examine", "aims",
              "aim", "addressing", "address", "achieving", "achieve", "enhancing",
              "enhance", "improve", "improving", "comprehensive", "critical",
              "importance", "important", "case", "cases", "context", "areas",
              "area", "term", "terms", "world", "towards", "toward",
              "many", "much", "particular", "specific", "overall", "different",
              "effective")

generic4 <- c("nature", "switzerland", "exclusive", "may", "help", "better",
              "issues", "identify", "identified", "good", "positive")

generic5 <- c("make", "makes", "therefore", "several", "way", "ways", "aspects",
              "problems", "people", "thus", "moreover", "furthermore", "hence",
              "given", "rather", "often", "increasingly", "become", "becomes",
              "becoming")

generic6 <- c("pte", "made", "necessary", "considered", "hand", "every", "possible",
              "faced", "general", "introduction", "aid", "lives", "life",
              "ltd", "inc", "llc", "gmbh", "bv", "sa", "ag")

generic7 <- c("eacute", "aacute", "iacute", "oacute", "uacute", "ccedil", "agrave",
              "egrave", "uuml", "ouml", "auml", "ntilde", "amp", "nbsp",
              "usepackage", "documentclass", "begin", "end", "textit", "mathrm")

igi <- c("igi", "chapters", "contributors", "prohibited", "delves", "readers",
         "publishing", "emphasizing", "harnessing", "revolutionize", "pivotal",
         "examples", "highlights", "insights", "transformative", "innovative",
         "solutions", "strategies")

corp <- VCorpus(VectorSource(txt))
corp <- tm_map(corp, removeWords, stopwords("english"))
corp <- tm_map(corp, removeWords, generic)
corp <- tm_map(corp, removeWords, generic2)
corp <- tm_map(corp, removeWords, generic3)
corp <- tm_map(corp, removeWords, generic4)
corp <- tm_map(corp, removeWords, generic5)
corp <- tm_map(corp, removeWords, generic6)
corp <- tm_map(corp, removeWords, generic7)
corp <- tm_map(corp, removeWords, igi)
corp <- tm_map(corp, stripWhitespace)

dtm  <- DocumentTermMatrix(corp)
dtm5 <- dtm[, slam::col_sums(dtm > 0) >= 5]

dim(dtm)
dim(dtm5)
1 - sum(slam::col_sums(dtm5)) / sum(slam::col_sums(dtm))
sum(slam::row_sums(dtm5) == 0)

tf <- sort(slam::col_sums(dtm5), decreasing = TRUE)
set.seed(1234)
pdf("fig_wordcloud.pdf", width = 8, height = 6.7)
wordcloud(names(tf), tf, max.words = 150, random.order = FALSE,
          colors = brewer.pal(8, "Dark2"), scale = c(4, 0.5))
dev.off()

saveRDS(dtm5, "dtm_lda.rds")
saveRDS(Mab,  "corpus_abstracts.rds")
writeLines(capture.output(sessionInfo()), "sessionInfo_preprocessing.txt")
