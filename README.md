# Replication package — Artificial Intelligence and the Sustainable Development Goals after the Pandemic: A Bibliometric and Topic Modelling Analysis

This repository contains the corpus, the R code, the curated dictionaries, the record identifiers
and the figures needed to reproduce the analyses in:

> Matino, S., Mainetti, L., Vergallo, R., & Grigorescu, A. (2026). *Artificial Intelligence and the
> Sustainable Development Goals after the Pandemic: A Bibliometric and Topic Modelling Analysis*.
> Preprint submitted to Elsevier.

The study analyses 5,240 documents on artificial intelligence (AI) and the Sustainable Development
Goals (SDGs) indexed in Scopus and Web of Science (January 2023 – September 2026). It combines
descriptive bibliometric analysis, co-word analysis of author keywords (Multiple Correspondence
Analysis and hierarchical clustering) and topic modelling of 5,190 abstracts with Latent Dirichlet
Allocation (LDA) and the Structural Topic Model (STM).

Repository: https://github.com/softengunisalento/ai-sdgs-bibliometrics-topic-modelling_rp

---

## 1. Repository structure

```
ai-sdgs-bibliometrics-topic-modelling_rp/
├── README.md
├── scripts/                        R code (run in numerical order)
│   ├── AI_SDG_2023_2026.Rproj      RStudio project file
│   ├── 01_corpus_cleaning.R
│   ├── 02_preprocessing_abstracts.R
│   ├── 03_lda.R
│   ├── 03b_model_selection.R
│   ├── 04_stm.R
│   ├── 05_sdg_mapping.R
│   ├── 06_technologies.R
│   └── 07_document_identifiers.R
├── results/                        Corpus, curated dictionaries, record identifiers and tabular outputs
│   ├── Bibliometrix_Export_Filemerge.RData
│   ├── document_identifiers.csv
│   ├── thesaurus_map.csv
│   ├── terms_for_removal_review.csv
│   └── searchK_results.csv
├── media/                          Figures of the paper (Fig1.pdf – Fig28.pdf)
└── output/                         R session information
    ├── sessionInfo_preprocessing.txt
    └── sessionInfo_lda.txt
```

---

## 2. Data

### 2.1 Search strategy (Table 1)

Searches were run in September 2026 on titles, abstracts and keywords.

| Database | Search string |
|----------|---------------|
| Scopus | `TITLE-ABS-KEY("sustainable development goal*" AND ("artificial intelligence" OR "AI" OR "large language model*" OR "LLM*" OR "generative AI" OR "generative artificial intelligence" OR "agentic AI" OR "agentic artificial intelligence"))` |
| Web of Science | `TS=("sustainable development goal*" AND ("artificial intelligence" OR "AI" OR "large language model*" OR "LLM*" OR "generative AI" OR "generative artificial intelligence" OR "agentic AI" OR "agentic artificial intelligence"))` |

### 2.2 Inclusion and exclusion criteria (Table 2)

| Criterion | Inclusion | Exclusion |
|-----------|-----------|-----------|
| Databases | Scopus and Web of Science | Other databases |
| Search fields | Title, abstract and keywords | Full text |
| Time span | Publication years 2023–2026 (up to September 2026) | Records published before 2023 or assigned to a 2027 issue |
| Language | English | Other languages |
| Document type | All document types | – |
| Publication status | Published records | Retracted records |
| Duplicates | One record per document after merging the two databases | Duplicate records |

### 2.3 Record selection (Fig. 2)

| Step | Scopus | Web of Science |
|------|-------:|---------------:|
| Records identified | 5,634 | 2,456 |
| After year filter (2023–2026) | 5,110 | 2,156 |
| After language filter (English) | 5,054 | 2,125 |
| After removal of retracted records | 5,049 | 2,121 |

The two sets were merged and deduplicated with `bibliometrix::mergeDbSources()`, giving 5,242
documents (1,928 duplicates removed). Two records assigned to a 2027 issue were then excluded, giving
the **final corpus of 5,240 documents**. Of these, 5,190 have a usable abstract and enter the topic
models (18 abstracts missing or shorter than 100 characters and 32 marked "no abstract available"
were excluded).

### 2.4 Data availability

The merged corpus is provided in `results/Bibliometrix_Export_Filemerge.RData`. The bibliographic
records come from Scopus and Web of Science and remain subject to the providers' terms of use. The
record identifiers in `results/document_identifiers.csv` allow the same documents to be retrieved
from the two databases (see Section 4.2).

### 2.5 Files in `results/`

| File | Description |
|------|-------------|
| `Bibliometrix_Export_Filemerge.RData` | Merged and deduplicated corpus exported from bibliometrix. It contains one object, `M` (class `bibliometrixDB`/`data.frame`), with 5,242 records and 100 fields in the standard bibliometrix field tags (`AU`, `TI`, `AB`, `DE`, `ID`, `PY`, `SO`, `DT`, `DI`, `UT`, `TC`, …). The two records with `PY = 2027` are excluded by the scripts, giving the final corpus of 5,240 documents. |
| `document_identifiers.csv` | The 5,240 documents of the final corpus. Columns: `source` (Scopus: 3,122; Web of Science: 2,118), `id` (Scopus EID or Web of Science UT), `doi` (available for 4,975 records), `year`, `in_topic_modelling` (`TRUE` for the 5,190 documents whose abstract was used in LDA and STM). Produced by `07_document_identifiers.R`. |
| `thesaurus_map.csv` | Thesaurus used to normalise author keywords (61 entries): spelling variants, plurals and acronyms mapped to a single form (e.g. `ai` and `artificial intelligence (ai)` → `artificial intelligence`). Columns: `variant`, `canonical`. |
| `terms_for_removal_review.csv` | The 572 most frequent author keywords after normalisation, with the manual review used to remove non-informative terms. Columns: `term`, `n` (frequency), `suggest` (reason suggested for removal: `country`, `method`, `generic` or empty), `remove` (1 = removed, 0 = kept; 20 terms removed). |
| `searchK_results.csv` | Semantic coherence (`semcoh`), exclusivity (`exclus`) and held-out likelihood (`heldout`) for K = 7, 9, 11, 13, 15. Produced by `03b_model_selection.R`. |

The corpus-specific stopword lists used for the abstracts are in `02_preprocessing_abstracts.R`
(vectors `generic`–`generic7` and `igi`) and the residual terms excluded from the FREX ranking are in
`03_lda.R` (vector `drop`). The search patterns for explicit SDG references are in
`05_sdg_mapping.R`, and those for AI techniques and digital technologies in `06_technologies.R`.

---

## 3. Computational requirements

All analyses were run in **R 4.6.0** on macOS Sequoia 15.6 (Apple Silicon, `aarch64-apple-darwin23`).

| Package | Version | Used for |
|---------|---------|----------|
| bibliometrix | 5.5.0 | corpus handling, bibliometric and co-word analysis |
| tm | 0.7-18 | text preprocessing, document-term matrix |
| ldatuning | 1.0.2 | metrics for the number of topics |
| topicmodels | 0.2-17 | LDA (Gibbs sampling) |
| stm | 1.3.8 | Structural Topic Model, `searchK` |
| slam | 0.1-55 | sparse matrices |
| tidytext | 0.4.3 | tidying model output |
| dplyr | 1.2.1 | data manipulation |
| stringr | 1.6.0 | string handling |
| ggplot2 | 4.0.3 | figures |
| patchwork | 1.3.2 | figure layout |
| wordcloud | 2.6 | word cloud |
| RColorBrewer | 1.1-3 | colour palettes |

Full session information is in `output/sessionInfo_preprocessing.txt` and `output/sessionInfo_lda.txt`.

```r
install.packages(c("bibliometrix", "tm", "ldatuning", "topicmodels", "stm", "slam",
                   "tidytext", "dplyr", "stringr", "ggplot2", "patchwork",
                   "wordcloud", "RColorBrewer"))
```

- **Randomness.** All stochastic steps use `set.seed(1234)` (and `control = list(seed = 1234)` for
  LDA). Small differences may still arise across platforms, BLAS libraries or package versions.
- **Parallelism.** `03_lda.R` runs `ldatuning::FindTopicsNumber()` with `mc.cores = 6L`
  (fork-based). On Windows set `mc.cores = 1L`.
- **Running time.** The `ldatuning` grid (K = 5–20) and `stm::searchK()` are the most expensive steps
  and may take from several minutes to a few hours.

---

## 4. Instructions for replication

### 4.1 Setup

The scripts read and write all files in the current working directory. Before running them:

1. Copy `Bibliometrix_Export_Filemerge.RData`, `thesaurus_map.csv` and
   `terms_for_removal_review.csv` from `results/` into `scripts/`.
2. Rename `Bibliometrix_Export_Filemerge.RData` to `Bibliometrix-Export-File-2026-09-09.RData`,
   the name loaded by `01_corpus_cleaning.R` and `06_technologies.R` (or edit the `load()` line in
   both scripts).
3. Open `scripts/AI_SDG_2023_2026.Rproj` in RStudio, or set the working directory to `scripts/`.

### 4.2 Rebuilding the corpus from the databases (optional)

Users with access to Scopus and Web of Science can download the corpus again instead of using the
`.RData` file:

1. Run the search strings of Section 2.1, restricted to the identifiers in
   `results/document_identifiers.csv` (by EID in Scopus and by UT/accession number in Web of
   Science). Without this restriction the queries return a different set of records, because the
   databases are continuously updated.
2. Export the full records in a format supported by bibliometrix (e.g. BibTeX for Scopus, plain text
   for Web of Science).
3. Import and merge the two exports:

   ```r
   library(bibliometrix)
   S <- convert2df("scopus.bib", dbsource = "scopus", format = "bibtex")
   W <- convert2df("wos.txt",    dbsource = "wos",    format = "plaintext")
   M <- mergeDbSources(S, W, remove.duplicated = TRUE)
   save(M, file = "Bibliometrix-Export-File-2026-09-09.RData")
   ```

### 4.3 Run order

| # | Script | Inputs | Main outputs | What it does |
|---|--------|--------|--------------|--------------|
| 1 | `01_corpus_cleaning.R` | `Bibliometrix-Export-File-2026-09-09.RData`, `thesaurus_map.csv`, `terms_for_removal_review.csv` | `corpus_clean.rds`, `corpus_clean.RData` | Keeps 2023–2026 records (5,240); harmonises document types and source titles; normalises author keywords with the thesaurus and removes the terms flagged `remove = 1`. |
| 2 | `02_preprocessing_abstracts.R` | `corpus_clean.rds` | `corpus_abstracts.rds`, `dtm_lda.rds`, `fig_wordcloud.pdf` | Keeps the 5,190 usable abstracts; converts to lowercase, removes punctuation, numbers, English stopwords and the corpus-specific stopwords (no stemming); builds the document-term matrix (24,573 terms) and keeps terms in ≥ 5 documents (7,434 terms). |
| 3 | `03_lda.R` | `dtm_lda.rds` | `ldatuning.rds`, `fig_ldatuning.pdf`, `lda_k11.rds`, `fig_topic_01.pdf` … `fig_topic_11.pdf`, `fig_frex_grid.pdf` | Computes Griffiths, CaoJuan, Arun and Deveaud for K = 5–20; fits LDA with K = 11 (Gibbs sampling, seed 1234, burn-in 1,000, 2,000 iterations, thin 100, default α = 50/K and δ = 0.1); plots the top 15 terms by β; computes FREX terms and prints the rows of Table 5. |
| 3b | `03b_model_selection.R` | `dtm_lda.rds`, `lda_k11.rds` | `lda_k7.rds`, `searchK_results.csv`, `fig_searchK.pdf` | Fits LDA with K = 7 for comparison; runs `stm::searchK()` for K = 7, 9, 11, 13, 15. |
| 4 | `04_stm.R` | `dtm_lda.rds`, `corpus_abstracts.rds` | `stm_k11.rds`, `fig_stm_summary.pdf`, `fig_stm_growing.pdf`, `fig_stm_declining.pdf`, `fig_stm_stable.pdf` | Fits the STM with K = 11, spectral initialisation and prevalence `~ year + dtype` (year continuous; document type in five categories, articles as reference); estimates covariate effects (Table 7) and plots topic trends. |
| 5 | `05_sdg_mapping.R` | `corpus_abstracts.rds`, `lda_k11.rds` | console output | Searches title, abstract and author keywords for explicit references to numbered SDGs (SDG 1–17, "Goal n"); assigns each document to its dominant LDA topic and cross-tabulates (Table 6). |
| 6 | `06_technologies.R` | `Bibliometrix-Export-File-2026-09-09.RData` | `technologies.csv`, `technologies_latex.txt` | Counts documents mentioning AI techniques and complementary digital technologies in title, abstract and author keywords, overall and by year (Table 8). |
| 7 | `07_document_identifiers.R` | `corpus_clean.rds`, `corpus_abstracts.rds` | `document_identifiers.csv` | Exports the record identifiers of the final corpus. |

To run the whole pipeline from R:

```r
setwd("path/to/ai-sdgs-bibliometrics-topic-modelling_rp/scripts")
scripts <- c("01_corpus_cleaning.R", "02_preprocessing_abstracts.R", "03_lda.R",
             "03b_model_selection.R", "04_stm.R", "05_sdg_mapping.R",
             "06_technologies.R", "07_document_identifiers.R")
for (s in scripts) source(s, echo = TRUE)
```

Intermediate objects (`*.rds`) are not included in the repository; they are regenerated by the scripts.

---

## 5. Figures

| Figure | Caption in the paper | Produced by |
|--------|----------------------|-------------|
| Fig. 1 | Research workflow | Drawn manually |
| Fig. 2 | Data selection flowchart | Drawn manually |
| Fig. 3 | Annual scientific production | biblioshiny |
| Fig. 4 | Most relevant sources by the number of articles | biblioshiny |
| Fig. 5 | Most relevant sources by the number of total citations | biblioshiny |
| Fig. 6 | Most cited documents by the total number of citations | biblioshiny |
| Fig. 7 | Most relevant author keywords by the number of occurrences | biblioshiny |
| Fig. 8 | Topic trends of author keywords | biblioshiny |
| Fig. 9 | The most used two-word combinations in publication titles (bigrams) | biblioshiny |
| Fig. 10 | Multiple correspondence analysis on author keywords | biblioshiny |
| Fig. 11 | Dendrogram based on multiple correspondence analysis on author keywords | biblioshiny |
| Fig. 12 | Wordcloud with the most frequent words in the abstracts | `02_preprocessing_abstracts.R` |
| Fig. 13 | Measures for selecting the optimal number of topics | `03_lda.R` |
| Fig. 14 | Top 15 words for the topic "Energy and mobility" | `03_lda.R` |
| Fig. 15 | Top 15 words for the topic "Agriculture and water" | `03_lda.R` |
| Fig. 16 | Top 15 words for the topic "Generative AI in education" | `03_lda.R` |
| Fig. 17 | Top 15 words for the topic "Machine learning models" | `03_lda.R` |
| Fig. 18 | Top 15 words for the topic "Geospatial and urban risk" | `03_lda.R` |
| Fig. 19 | Top 15 words for the topic "AI, society and human development" | `03_lda.R` |
| Fig. 20 | Top 15 words for the topic "Healthcare" | `03_lda.R` |
| Fig. 21 | Top 15 words for the topic "Decision support and language systems" | `03_lda.R` |
| Fig. 22 | Top 15 words for the topic "Business and organisations" | `03_lda.R` |
| Fig. 23 | Top 15 words for the topic "Finance and ESG" | `03_lda.R` |
| Fig. 24 | Top 15 words for the topic "Research synthesis" | `03_lda.R` |
| Fig. 25 | Top terms in each topic using the Structural Topic Model | `04_stm.R` |
| Fig. 26 | Expected topic proportions by publication time: increasing topics | `04_stm.R` |
| Fig. 27 | Expected topic proportions by publication time: decreasing topics | `04_stm.R` |
| Fig. 28 | Expected topic proportions by publication time: stable topics | `04_stm.R` |

Figures 3–11 were produced with the bibliometrix web interface (`bibliometrix::biblioshiny()`) on the
cleaned corpus (`corpus_clean.RData` from `01_corpus_cleaning.R`), with these settings:

- Fig. 3–7 and Fig. 9: top 25 items; Fig. 7 on author keywords, Fig. 9 on title bigrams.
- Fig. 8: trend topics on author keywords, 2023–2026.
- Fig. 10–11: conceptual structure on the 40 most frequent author keywords; Multiple Correspondence
  Analysis followed by hierarchical clustering (average linkage on the Euclidean distances between
  the MCA coordinates) into eight clusters (dendrogram cut = 1.2). The first two dimensions explain
  29.56% and 26.63% of the variance. Author keywords are available for 4,256 of the 5,240 documents.

---

## 6. Tables

| Table | Caption in the paper | Source |
|-------|----------------------|--------|
| Table 1 | Search strings used for data collection in Scopus and Web of Science | Section 2.1 of this README |
| Table 2 | Inclusion and exclusion criteria | Section 2.2 of this README |
| Table 3 | Main information on publications | biblioshiny |
| Table 4 | Top countries by number of documents and top countries by citations | biblioshiny (country of the corresponding author) |
| Table 5 | Top 15 terms by FREX score for each topic | `03_lda.R` |
| Table 6 | Explicit references to numbered SDGs by topic | `05_sdg_mapping.R` |
| Table 7 | Estimated effect of publication year on topic prevalence (STM) | `04_stm.R` |
| Table 8 | Documents mentioning the main AI techniques and complementary digital technologies, overall and by year of publication | `06_technologies.R` |

---

## 7. Topic labels

**LDA (K = 11):** 1 Energy and mobility · 2 Agriculture and water · 3 Generative AI in education ·
4 Machine learning models · 5 Geospatial and urban risk · 6 AI, society and human development ·
7 Healthcare · 8 Decision support and language systems · 9 Business and organisations ·
10 Finance and ESG · 11 Research synthesis.

**STM (K = 11):** 1 Business and supply chains · 2 Machine learning and explainable AI ·
3 Smart cities and energy systems · 4 Research synthesis · 5 Health and clinical NLP ·
6 Geospatial and environmental risk · 7 Agriculture, food and water ·
8 Energy transition and carbon economics · 9 Generative AI in education ·
10 Technology acceptance · 11 Governance, finance and equity.

The two models rest on different assumptions and therefore produce different groupings, numbering
and labels.

---

## 8. Citation

```bibtex
@unpublished{matino2026aisdgs,
  title  = {Artificial Intelligence and the Sustainable Development Goals after the Pandemic:
            A Bibliometric and Topic Modelling Analysis},
  author = {Matino, Sara and Mainetti, Luca and Vergallo, Roberto and Grigorescu, Adriana},
  year   = {2026},
  note   = {Preprint submitted to Elsevier}
}
```

---

## 9. Authors and contact

| Author | Affiliation | ORCID |
|--------|-------------|-------|
| Sara Matino (corresponding author) | University of Salento, Department of Law, Lecce, Italy | [0009-0000-6067-2085](https://orcid.org/0009-0000-6067-2085) |
| Luca Mainetti | University of Salento, Department of Innovation Engineering, Lecce, Italy | [0000-0001-9387-9277](https://orcid.org/0000-0001-9387-9277) |
| Roberto Vergallo | Pegaso Digital University, Naples, Italy | [0000-0003-3560-806X](https://orcid.org/0000-0003-3560-806X) |
| Adriana Grigorescu | National University of Political Studies and Public Administration (SNSPA), Bucharest, Romania; Academy of Romanian Scientists, Bucharest, Romania; National Institute for Economic Research "Costin C. Kiriţescu", Romanian Academy, Bucharest, Romania | [0000-0003-4212-6974](https://orcid.org/0000-0003-4212-6974) |

Contact: Sara Matino — sara.matino@unisalento.it
