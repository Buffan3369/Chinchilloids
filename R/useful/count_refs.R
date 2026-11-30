library(tidyverse)
## Load bibtex -----------------------------------------------------------------
bib <- readLines("./Manuscript/R0/references1.bib")
## Get article bibtex code -----------------------------------------------------
  # Articles
bib_code_name_a <- grep("@article", bib)
article_list <- gsub("article\\{", "", bib[bib_code_name_a])
  # Book Chapters
bib_code_name_c <- grep("@inbook", bib)
chapter_list <- gsub("inbook\\{", "", bib[bib_code_name_c])
  # Merge
paper_list <- gsub(",", "", c(article_list, chapter_list))
## Load main text --------------------------------------------------------------
main <- readLines("./Manuscript/R0/Main_text-SB.qmd")
## Function to count the number of occurrences of a reference in a string ------
count_ref <- function(line, ref){
  spl <- strsplit(line, split = ref)[[1]]
  return(max(length(spl)-1, 0))
}
## Apply to the whole text -----------------------------------------------------
count_refs_text <- function(ref, text){
  a <- sapply(X = text, FUN = count_ref, ref = ref)
  return(sum(a))
}
## Count table -----------------------------------------------------------------
ct_tbl <- data.frame(Reference = paper_list,
                     Nb_citation = sapply(X = paper_list, FUN = count_refs_text, text = main))
ct_tbl <- ct_tbl |> 
  filter(Nb_citation > 0) |> 
  arrange(desc(Nb_citation))
## Export table of references cited > 3 times ----------------------------------
ct_tbl_3 <- ct_tbl |> filter(Nb_citation > 3)
write.csv(ct_tbl_3, "./Data/supp_tbl/Number_refs_R0.csv", row.names = F, quote = F)
