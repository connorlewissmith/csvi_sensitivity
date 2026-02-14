# 04_joint_pca_production.R

# This script allows for a more in depth look at the summary stats of the index measures for given years.
# It also allows for the consturction of a joint PCA approach if looking to conduct a temporal analysis.

# Load libraries
library(tidyverse)
library(psych)
library(ggplot2)
library(here)
library(csviRtools)
library(lubridate)
library(readxl)

# Load most recent inputs
input_data <- read_rds(here("outputs", "products", "wc_fishing_indices", "confidential", "individual_pca_inputs.Rds"))

# Calculate individual fishing engagement ----
eng_df <- landings_table %>%
  select(POUNDS, VALUE, DEALERNUM, COMMPMT)
pca_eng <- principal(eng_df, nfactors = 1, rotate = "varimax", scores = TRUE)
scores_eng <- data.frame("Engagment_Reliance" = pca_eng$scores)

# Display engagement results for use in paper's result table ----
table1 <- pca_table(landings_table, c("POUNDS", "VALUE", "DEALERNUM", "COMMPMT"))
table1

# Calculate fishing reliance ----
rel_df <- landings_table %>%
  select(POP_POUNDS, POP_VALUE, POP_DEALERNUM, POP_COMMPMT)

pca_rel <- principal(rel_df, nfactors = 1, rotate = "varimax", scores = TRUE)
scores_rel <- data.frame("Recreational_Reliance" = pca_rel$scores)

# Display reliance results for use in paper's result table ----
table2 <- pca_table(landings_table, c("POP_POUNDS", "POP_VALUE", "POP_DEALERNUM", "POP_COMMPMT"))
table2

# Combine
eng_pca <- bind_cols(landings_table, scores_eng) %>%
  rename(Engagement = PC1)

rel_pca <- bind_cols(landings_table, scores_rel) %>%
  rename(Reliance = PC1)

joint_pca <- eng_pca %>% full_join(rel_pca)