# Replication package

**Artificial Intelligence and the Sustainable Development Goals in the Age of Generative AI: A Bibliometric and Topic Modelling Analysis**

Sara Matino, Luca Mainetti, Roberto Vergallo (University of Salento) and Adriana Grigorescu (SNSPA, Bucharest)

This repository contains the R scripts, the auxiliary files and the identifiers of the documents needed to reproduce the analyses and figures reported in the article.

## Contents

| File | Description |
|---|---|
| `01_corpus_cleaning.R` | Builds the corpus: time window 2023–2026, harmonisation of document types and source names, normalisation of author keywords |
| `02_preprocessing_abstracts.R` | Selects the abstracts and builds the document-term matrix used for topic modelling |
| `03_lda.R` | Metrics for the number of topics (`ldatuning`), LDA with K = 11, top terms and FREX scores |
| `03b_model_selection.R` | Comparison with the K = 7 solution; semantic coherence and exclusivity for K = 7, 9, 11, 13, 15 |
| `04_stm.R` | Structural Topic Model with K = 11 and covariates year and document type |
| `05_sdg_mapping.R` | Explicit references to numbered SDGs, overall and by LDA topic |
| `06_technologies.R` | AI techniques and complementary digital technologies mentioned in the corpus (RQ2) |
| `07_document_identifiers.R` | Exports the list of analysed documents |
| `thesaurus_map.csv` | Thesaurus used to merge spelling variants and acronyms of author keywords |
| `terms_for_removal_review.csv` | Most frequent author keywords; terms with `remove = 1` are excluded from the analysis |
| `document_identifiers.csv` | Database, record identifier, DOI and year of the 5,240 documents |
| `searchK_results.csv` | Semantic coherence, exclusivity and held-out likelihood by number of topics |
| `sessionInfo_preprocessing.txt`, `sessionInfo_lda.txt` | R session information (R and package versions) |
| `Fig1.pdf` – `Fig28.pdf` | Figures of the article |
| `AI_SDG_2023_2026.Rproj` | RStudio project file |

## Data

The analysis is based on records exported from Scopus (Elsevier) and Web of Science Core Collection (Clarivate). These records are licensed and cannot be redistributed, so the repository does not include the original exports or the merged data file.

`document_identifiers.csv` lists every document in the final corpus:

| Column | Content |
|---|---|
| `source` | Database from which the record was kept after deduplication (Scopus: 3,122; Web of Science: 2,118) |
| `id` | Scopus EID (`2-s2.0-...`) or Web of Science accession number (`WOS:...`) |
| `doi` | DOI, when available (4,975 documents) |
| `year` | Publication year |
| `in_topic_modelling` | `TRUE` for the 5,190 documents with an abstract used in LDA and STM |

### Rebuilding the corpus

Users with access to Scopus and Web of Science can rebuild the corpus as follows.

1. Run the search strings below on titles, abstracts and keywords.

   Scopus:
   ```
   TITLE-ABS-KEY("sustainable development goal*" AND ("artificial intelligence" OR "AI" OR "large language model*" OR "LLM*" OR "generative AI" OR "generative artificial intelligence" OR "agentic AI" OR "agentic artificial intelligence"))
   ```
   Web of Science:
   ```
   TS=("sustainable development goal*" AND ("artificial intelligence" OR "AI" OR "large language model*" OR "LLM*" OR "generative AI" OR "generative artificial intelligence" OR "agentic AI" OR "agentic artificial intelligence"))
   ```
2. Restrict the results to publication years 2023–2026 and to documents in English, and remove retracted records. The searches for the article were run in September 2026 and returned 5,049 records in Scopus and 2,121 in Web of Science after these filters.
3. Export the Scopus records as CSV and the Web of Science records as plain text.
4. Import the files in `bibliometrix`/`biblioshiny` and merge them with `mergeDbSources`, removing duplicates (1,928 duplicates; 5,242 documents).
5. Save the merged data frame `M` as `Bibliometrix-Export-File-2026-09-09.RData` in the project folder. This is the input file of `01_corpus_cleaning.R` and `06_technologies.R`.

Since the databases are updated continuously, a new search may return a slightly different set of records. `document_identifiers.csv` can be used to select exactly the documents analysed in the article.

## Software

R 4.6.0 on macOS 15.6. Packages and versions used:

| Package | Version |
|---|---|
| bibliometrix | 5.5.0 |
| tm | 0.7-18 |
| slam | 0.1-55 |
| wordcloud | 2.6 |
| RColorBrewer | 1.1-3 |
| topicmodels | 0.2-17 |
| ldatuning | 1.0.2 |
| stm | 1.3.8 |
| tidytext | 0.4.3 |
| dplyr | 1.2.1 |
| stringr | 1.6.0 |
| ggplot2 | 4.0.3 |
| patchwork | 1.3.2 |

The complete list is in the two `sessionInfo` files.

## Running the scripts

Open `AI_SDG_2023_2026.Rproj` in RStudio, place `Bibliometrix-Export-File-2026-09-09.RData` in the project folder and run the scripts in this order:

| Order | Script | Input | Output | Values reported in the article |
|---|---|---|---|---|
| 1 | `01_corpus_cleaning.R` | `Bibliometrix-Export-File-2026-09-09.RData`, `thesaurus_map.csv`, `terms_for_removal_review.csv` | `corpus_clean.rds` | 5,240 documents; 984 without author keywords |
| 2 | `02_preprocessing_abstracts.R` | `corpus_clean.rds` | `corpus_abstracts.rds`, `dtm_lda.rds`, `fig_wordcloud.pdf` | 5,190 abstracts; matrix of 5,190 documents × 7,434 terms |
| 3 | `03_lda.R` | `dtm_lda.rds` | `ldatuning.rds`, `lda_k11.rds`, `fig_ldatuning.pdf`, `fig_topic_01.pdf`–`fig_topic_11.pdf`, `fig_frex_grid.pdf` | LDA topics and FREX terms (Table 3) |
| 4 | `03b_model_selection.R` | `dtm_lda.rds`, `lda_k11.rds` | `lda_k7.rds`, `searchK_results.csv`, `fig_searchK.pdf` | Semantic coherence and exclusivity |
| 5 | `04_stm.R` | `dtm_lda.rds`, `corpus_abstracts.rds` | `stm_k11.rds`, `fig_stm_summary.pdf`, `fig_stm_growing.pdf`, `fig_stm_declining.pdf`, `fig_stm_stable.pdf` | Effect of publication year on topic prevalence |
| 6 | `05_sdg_mapping.R` | `corpus_abstracts.rds`, `lda_k11.rds` | printed in the console | 29.4% of documents cite a numbered SDG; SDG references by topic (Table 4) |
| 7 | `06_technologies.R` | `Bibliometrix-Export-File-2026-09-09.RData` | `technologies.csv`, `technologies_latex.txt` | AI techniques and digital technologies by year |
| 8 | `07_document_identifiers.R` | `corpus_clean.rds`, `corpus_abstracts.rds` | `document_identifiers.csv` | – |

All models are estimated with `set.seed(1234)`. LDA uses Gibbs sampling with burn-in 1,000, 2,000 iterations and thin 100. `03_lda.R` runs `ldatuning` on 6 cores (`mc.cores = 6L`); this value can be changed according to the available hardware.

### Analyses carried out in biblioshiny

The descriptive analyses and the co-word analysis were carried out in `biblioshiny` on `corpus_clean.RData`, the output of `01_corpus_cleaning.R`:

- annual scientific production, most relevant sources, most cited documents, most frequent author keywords, trend topics and bigrams in titles;
- conceptual structure of author keywords: Multiple Correspondence Analysis on the 40 most frequent terms, with hierarchical clustering of the MCA coordinates into 8 clusters.

## Figures

| File | Figure in the article | Produced by |
|---|---|---|
| `Fig1.pdf` | Research workflow | Authors |
| `Fig2.pdf` | Data selection flowchart | Authors |
| `Fig3.pdf` | Annual scientific production | biblioshiny |
| `Fig4.pdf` | Most relevant sources by number of articles | biblioshiny |
| `Fig5.pdf` | Most relevant sources by total citations | biblioshiny |
| `Fig6.pdf` | Most cited documents | biblioshiny |
| `Fig7.pdf` | Most relevant author keywords | biblioshiny |
| `Fig8.pdf` | Trend topics of author keywords | biblioshiny |
| `Fig9.pdf` | Most used bigrams in titles | biblioshiny |
| `Fig10.pdf` | Multiple correspondence analysis on author keywords | biblioshiny |
| `Fig11.pdf` | Dendrogram of the MCA clusters | biblioshiny |
| `Fig12.pdf` | Wordcloud of the abstracts | `02_preprocessing_abstracts.R` |
| `Fig13.pdf` | Measures for selecting the number of topics | `03_lda.R` |
| `Fig14.pdf` – `Fig24.pdf` | Top 15 terms of LDA topics 1–11 | `03_lda.R` |
| `Fig25.pdf` | Top terms and expected topic proportions (STM) | `04_stm.R` |
| `Fig26.pdf` | STM topics increasing over time | `04_stm.R` |
| `Fig27.pdf` | STM topics decreasing over time | `04_stm.R` |
| `Fig28.pdf` | STM topics stable over time | `04_stm.R` |

## Licence

The R scripts are released under the MIT License. The CSV files and the figures are released under the Creative Commons Attribution 4.0 International License (CC BY 4.0). See `LICENSE` for the full text.

## Citation

If you use this material, please cite the article:

Matino, S., Mainetti, L., Vergallo, R., Grigorescu, A. (2026). Artificial Intelligence and the Sustainable Development Goals in the Age of Generative AI: A Bibliometric and Topic Modelling Analysis. *Heliyon*. DOI: [to be added]

## Contact

Sara Matino, University of Salento – sara.matino@unisalento.it
