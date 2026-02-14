#' CSVI Index Definitions
#'
#' Configuration file defining the social vulnerability indices and their
#' component variables.

# Variables to invert (lower values = higher vulnerability)
inverse_vars <- c(
  "PCTEMPFEMA_EST",
  "PCTLABFORCE_EST",
  "PCTRECSOC_EST",
  "MED_GRRNT_EST",
  "MED_MTMRG_EST",
  "HUMNR_EST",
  "PCTMBLHM_EST"
)

# Social vulnerability index definitions
# Each index is a named list of ACS variables
indexes <- list(
  urban_sprawl_index = c(
    "POPDENS_EST",
    "MEDHOMVAL_EST",
    "PCTUNEMPLD_EST"
  ),
  
  personal_disruption = c(
    "PCTUNEMPLD_EST",
    "PCTNODIPLOMA_EST",
    "PCTPOV_EST",
    "PCTFEMALESEPARATD_EST"
  ),
  
  pop_composition = c(
    "POPWNPCT_EST",
    "POP0_5PCT_EST",
    "PCTSPKENGNTWL_EST"
  ),
  
  poverty = c(
    "PCTPUBLICASSIST_EST",
    "PCTFMINPOV_EST",
    "PCTCHLDPOV_EST"
  ),
  
  labor_force_str = c(
    "PCTEMPFEMA_EST",
    "PCTLABFORCE_EST",
    "PCTRECSOC_EST"
  ),
  
  housing_characteristics = c(
    "MED_GRRNT_EST",
    "MED_MTMRG_EST",
    "PCTMBLHM_EST"
  ),
  
  housing_disrupt = c(
    "PCTCHGMRG_EST",
    "PCTCHNGHOMVAL_EST",
    "PCTOWNRMTHLYCST_EST"
  ),
  
  retiree_migration = c(
    "PCTHHUOVER65_EST",
    "PCTRECSOC_EST",
    "PCTRECRET_EST",
    "PCTLABFORCE_EST"
  )
)
