#' PCA Functions for CSVI Analysis
#'
#' Functions for performing Principal Component Analysis and generating
#' diagnostic tables for social vulnerability indices.

#' Reference loadings for sign correction
#'
#' Expected sign direction for variables that need consistent orientation.
#' Based on historical patterns (2009-2021). Positive values mean the variable
#' should load positively; negative values mean it should load negatively.
#' Variables not listed will not be used for sign correction.
reference_loading_signs <- list(
  housing_characteristics = c(
    "MED_GRRNT_EST" = 1,   # Should load positive (higher rent = higher vulnerability after inversion)
    "MED_MTMRG_EST" = 1,   # Should load positive (higher mortgage = higher vulnerability after inversion)
    "PCTMBLHM_EST" = -1    # Should load negative (more mobile homes = higher vulnerability after inversion)
  )
)

#' Determine if PCA scores need sign correction
#'
#' Compares loadings against reference signs and returns TRUE if scores
#' should be flipped to maintain directional consistency.
#'
#' @param loadings Named vector of PCA loadings
#' @param index_name Name of the index being calculated
#' @return Logical indicating if scores should be negated
needs_sign_flip <- function(loadings, index_name) {
  if (!index_name %in% names(reference_loading_signs)) {
    return(FALSE)
  }
  
  ref_signs <- reference_loading_signs[[index_name]]
  common_vars <- intersect(names(loadings), names(ref_signs))
  
  if (length(common_vars) == 0) {
    return(FALSE)
  }
  
  # Calculate agreement: positive if loadings match reference direction
  agreement <- sum(sign(loadings[common_vars]) == ref_signs[common_vars])
  disagreement <- length(common_vars) - agreement
  
  
  # Flip if majority of loadings disagree with reference
  return(disagreement > agreement)
}

#' Generate PCA loadings table with diagnostics
#'
#' Performs PCA on specified variables and returns a table with loadings,
#' KMO adequacy measures, and Bartlett's test results.
#'
#' @param df Data frame containing the variables
#' @param cols Character vector of column names to include in PCA
#' @param index_name Name of the index (used for sign correction)
#' @return Data frame with loadings and diagnostic statistics
pca_table <- function(df, cols, index_name = NULL) {
  df <- df[, cols]
  cor_matrix <- stats::cor(df, use = "pairwise.complete.obs")
  
  pca_res <- psych::principal(df, nfactors = 1, rotate = "varimax", scores = TRUE)
  
  # Get raw loadings
  raw_loadings <- as.numeric(pca_res$loadings[1:ncol(df)])
  loadings_vec <- setNames(raw_loadings, cols)
  
  # Apply sign correction if needed
  flip_sign <- needs_sign_flip(loadings_vec, index_name)
  corrected_loadings <- if (flip_sign) -raw_loadings else raw_loadings
  
  loadings_table <- data.frame(Variables = cols)
  loadings_table$Loadings <- corrected_loadings
  
  loadings_table$`Variable KMO` <- as.numeric(psych::KMO(cor_matrix)$MSAi)
  loadings_table$`Overall KMO` <- psych::KMO(cor_matrix)$MSA
  loadings_table$`Proportion of Variance` <- pca_res$Vaccounted[2, 1]
  loadings_table$`SS Loadings` <- pca_res$Vaccounted[1, 1]
  
  loadings_table$`Bartlett's Test` <-
    psych::cortest.bartlett(cor_matrix, n = nrow(df))$p.value
  
  # Add sign correction flag for transparency
  loadings_table$sign_corrected <- flip_sign
  
  return(loadings_table)
}

#' Calculate PCA scores for an index
#'
#' @param df Data frame with variables for PCA
#' @param vars Character vector of variable names
#' @param index_name Name of the index (used for sign correction)
#' @return Numeric vector of PCA scores (first principal component)
calculate_pca_scores <- function(df, vars, index_name = NULL) {
  sv_df <- df %>%
    dplyr::select(dplyr::all_of(vars)) %>%
    tidyr::drop_na()
  
  if (nrow(sv_df) < 10) {
    return(NULL)
  }
  
  pca_res <- psych::principal(sv_df, nfactors = 1, rotate = "varimax", scores = TRUE)
  
  # Apply sign correction if needed
  loadings_vec <- setNames(as.numeric(pca_res$loadings[, 1]), vars)
  flip_sign <- needs_sign_flip(loadings_vec, index_name)
  
  scores <- rep(NA, nrow(df))
  raw_scores <- pca_res$scores[, 1]
  
  if (flip_sign) {
    raw_scores <- -raw_scores
  }
  
  scores[complete.cases(df[, vars])] <- raw_scores
  
  return(scores)
}

#' Add diagnostic flags to PCA results
#'
#' Flags results that fail quality thresholds:
#' - Proportion of variance < 0.45
#' - Overall KMO < 0.50
#' - Any |loading| < 0.35
#' - Bartlett's test p-value >= 0.05
#'
#' @param diag_df Data frame from pca_table()
#' @return Data frame with added flag columns
add_diagnostic_flags <- function(diag_df) {
  diag_df %>%
    dplyr::mutate(
      flag_variance = `Proportion of Variance` < 0.45,
      flag_kmo = `Overall KMO` < 0.50,
      flag_loading = abs(Loadings) < 0.35,
      flag_bartlett = `Bartlett's Test` >= 0.05
    ) %>%
    dplyr::group_by(Index, YEAR) %>%
    dplyr::mutate(
      any_loading_flag = any(flag_loading),
      flags_summary = paste0(
        ifelse(first(flag_variance), "VAR ", ""),
        ifelse(first(flag_kmo), "KMO ", ""),
        ifelse(any_loading_flag, "LOAD ", ""),
        ifelse(first(flag_bartlett), "BART", "")
      ),
      flags_summary = trimws(flags_summary),
      pass_all = flags_summary == ""
    ) %>%
    dplyr::ungroup()
}

#' Summarize diagnostic flags by index and year
#'
#' @param flagged_diag Data frame with diagnostic flags
#' @return Summary data frame with one row per index-year
summarize_diagnostics <- function(flagged_diag) {
  flagged_diag %>%
    dplyr::group_by(Index, YEAR) %>%
    dplyr::summarise(
      n_variables = dplyr::n(),
      prop_variance = dplyr::first(`Proportion of Variance`),
      overall_kmo = dplyr::first(`Overall KMO`),
      min_abs_loading = min(abs(Loadings)),
      bartlett_p = dplyr::first(`Bartlett's Test`),
      flag_variance = dplyr::first(flag_variance),
      flag_kmo = dplyr::first(flag_kmo),
      flag_loading = any(flag_loading),
      flag_bartlett = dplyr::first(flag_bartlett),
      flags = dplyr::first(flags_summary),
      pass_all = dplyr::first(pass_all),
      .groups = "drop"
    ) %>%
    dplyr::arrange(YEAR, Index)
}
