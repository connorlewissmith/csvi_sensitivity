# CSVI Component Sensitivity Analysis

Analysis of how individual components of the Community Social Vulnerability Index (CSVI) affect community rankings.

## Overview

The CSVI composite score is calculated as an additive combination of six standardized indicators:

| Component | Description |
|-----------|-------------|
| LabFrc_Rev | Labor Force characteristics |
| HsChr_Rev | Housing Characteristics |
| Pvrty | Poverty indicators |
| PopCom | Population Composition |
| PerDis | Personal Disruption |
| HsDis | Housing Disruption |

Communities are ranked using standard deviation thresholds (calculated within each year):
- **High**: Score ≥ 1 SD
- **Medium High**: Score ≥ 0.5 SD and < 1 SD
- **Medium**: Score ≥ 0 and < 0.5 SD
- **Low**: Score < 0

## Key Findings

- **PopCom** has the largest impact on rankings (25.6% of communities change rank when excluded)
- **PerDis** and **Pvrty** are most predictive of composite rank (r = 0.82 and 0.79)
- **Pvrty** and **PerDis** are highly correlated (r = 0.85), suggesting potential redundancy
- **HsDis** is the most independent component, contributing unique information

## Files

```
├── data/
│   └── social_vulnerability.RDS    # Source data (2009-2023)
├── csvi_component_sensitivity.Rmd  # Main analysis (RMarkdown)
├── csvi_component_sensitivity.html # Rendered report
└── README.md
```

## Usage

Open `csvi_component_sensitivity.html` in a browser to view the full report, or re-render the analysis:

```r
rmarkdown::render("csvi_component_sensitivity.Rmd")
```

## Requirements

- R (≥ 4.0)
- Packages: `dplyr`, `tidyr`, `ggplot2`, `scales`, `viridis`, `gridExtra`, `knitr`, `kableExtra`, `rmarkdown`

Install dependencies:
```r
install.packages(c("dplyr", "tidyr", "ggplot2", "scales", "viridis",
                   "gridExtra", "knitr", "kableExtra", "rmarkdown"))
```

## Data

Analysis covers 11,921 complete community-year observations across 15 years (2009-2023) from the Pacific Coast region.
