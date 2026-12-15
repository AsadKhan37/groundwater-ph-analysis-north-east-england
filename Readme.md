# Groundwater pH in North East England (2023–2025)

**How did groundwater pH vary across monitoring locations in Northumberland, Durham and Tees between 2023 and 2025?**

The annual median changed by just 0.06 pH units over three years. That small change masks differences between locations. From 2024 to 2025, the annual median stayed at 7.40, yet median pH fell at 22 of the 42 locations sampled in both years.

[Quarto report source](report/groundwater_ph.qmd) · [Rendered HTML report](report/groundwater_ph.html) · [Analysis scripts](src/)

## Findings

The analysis covers 253 groundwater pH observations in the Environment Agency’s `GROUNDWATER - NORTH EAST AREA` sub-area.

| Year | Observations | Locations | Median pH | Standard deviation | Observed range | Locations within pH 6.5–8.5 |
|---|---:|---:|---:|---:|---:|---:|
| 2023 | 57 | 57 | 7.34 | 0.73 | 5.4–9.4 | 48/57 (84.2%) |
| 2024 | 48 | 42 | 7.40 | 0.56 | 5.3–8.9 | 39/42 (92.9%) |
| 2025 | 148 | 75 | 7.40 | 0.53 | 5.3–9.4 | 72/75 (96.0%) |

The annual median describes all observations, so locations sampled more often carry more weight. The final column counts each location once. The report uses **6.5–8.5** as an exploratory comparison interval. It gives no external basis for those limits, so the percentages cannot establish regulatory compliance or overall water quality.

### Did individual locations remain stable?

To assess stability descriptively, the analysis compares annual medians, the spread of readings and the direction of change in each location’s annual median. It sets no threshold for a meaningful change.

| Years compared | Locations sampled in both years | Increased | Decreased | Unchanged |
|---|---:|---:|---:|---:|
| 2023–2024 | 33 | 18 | 12 | 3 |
| 2024–2025 | 42 | 17 | 22 | 3 |

The standard deviation fell from 0.73 to 0.53, although the 2025 readings still ranged from 5.3 to 9.4. The matched comparisons show how often pH rose or fell. They do not tell us how large those changes were.

## Data and methods

The project follows CRISP-DM, from defining the monitoring question to communicating the findings in a Quarto report. The three annual CSV files come from the [Environment Agency Water Quality Data service](https://environment.data.gov.uk/water-quality).

1. **Inspect the records.** Check for missing values, blank text fields, duplicate records, zero coordinates and unusual pH results. A missing value (`NA`) and an empty string (`""`) can be stored differently in R. Zero is a valid coordinate globally, so any flagged coordinate needs a geographical check.
2. **Prepare the sample.** Combine the annual data, select pH records for the target groundwater sub-area and derive the sampling year. Retain monitoring identifiers to match locations across years.
3. **Compare distributions.** Summarise the readings by year. Use boxplots to examine the middle 50% of readings and potential outliers alongside the numerical summaries.
4. **Compare locations.** Match locations across consecutive years and compare their annual median pH values.

## What can pH tell us about groundwater quality?

pH describes how acidic or alkaline water is. **In 2025, 72 of 75 monitored locations fell within the selected pH interval. That does not mean 96% of locations had good water quality or water safe to drink.** Two samples can have the same pH and very different nitrate concentrations.

The conclusion in the [original report](report/groundwater_ph.html) that groundwater quality improved goes beyond the evidence. The observed increase applies only to the share of sampled locations within the selected pH interval. A decrease in pH alone also tells us nothing about whether conditions improved or deteriorated.

A broader assessment would depend on the intended use of the water and local risks. This project did not analyse the following indicators.

| Question | Additional measurements | What they would add |
|---|---|---|
| Are chemical pollutants present? | Nitrate, individual pesticides and metals such as lead | Direct measurements of contaminants that pH alone cannot detect |
| Is salinity changing? | Electrical conductivity and chloride | Evidence of changes in dissolved salts |
| Could faecal contamination be present? | *E. coli* testing | A microbial indicator relevant when assessing drinking-water safety |

For a follow-up study, match these measurements to pH readings by site and sampling date. Compare them with criteria appropriate to the intended use. Local geology, rainfall and nearby land use would help interpret differences between sites.

For context, see [England’s groundwater quality standards](https://assets.publishing.service.gov.uk/media/5a800055ed915d74e622be43/groundwater-ea-direction.pdf#page=7) and the [WHO guidelines for drinking-water quality](https://www.who.int/publications/i/item/9789240121225). These sources inform the proposed follow-up. The project selected 6.5–8.5 for exploratory comparison.

## Sampling and coverage limitations

The three source files contain 390,272 records across multiple measurements and locations. The final 253 observations represent about **0.065%** of those records. This percentage reflects the narrow scope of the question. It is not a data error rate.

The number of locations rose from 42 in 2024 to 75 in 2025. Changes in which locations were sampled and how often they were visited could explain part of the increase in the percentage within the comparison interval. **The results do not establish that groundwater quality improved across the region.**

A follow-up study could sample the same locations in the same seasons over more years and report the size of each paired change. That would help separate seasonal variation from longer-term changes at individual sites.

## Code limitations and planned improvements

The following observations apply to the original R scripts and Quarto report. The proposed changes have yet to be implemented.

| Current limitation | Consequence | Proposed improvement |
|---|---|---|
| Several scripts read the same CSV files. | Repeated file reads slow down rendering. | Load each annual file once and pass the data to the preparation and analysis steps. |
| Some missing-value checks use manual loops. | Repeated checks can become slow on larger datasets. | Count missing values across columns with `summarise()` and `across()`, keeping blank strings separate. |
| Several steps repeat `unique()` calls. | Repeated logic makes comparisons across years harder to maintain. | Use `distinct(Year, samplingPoint.notation)` for site-year pairs and `group_by()` for annual summaries. |
| The report checks input paths after calling `read.csv()`. | A missing file stops execution before the intended diagnostic appears. | Move the input check below into the report before the first read. |
| Scripts and the report load the same packages, and some chunks repeat the global `include: false` setting. | Dependencies and output settings are harder to maintain. | Centralise package loading and set local options only when overriding a global default. |
| Some chunks lack an explanation of their purpose. | Readers can struggle to see why a transformation or comparison is needed. | Add a short comment explaining what each chunk does and why. |

### Version control

The assessed copy contained uncommitted changes, and some earlier commit messages were vague. For future revisions, review `git status` and `git diff`, commit related changes together and describe the specific change in each message.

## Reproduce the report

Install R and Quarto. RStudio is optional. Open the repository root, where the `data/`, `src/` and `report/` folders sit together.

**1. Install the R packages** in the R console.

```r
install.packages(c("readr", "dplyr", "ggplot2", "tibble", "knitr", "rmarkdown"))
```

**2. Check the input files** before running the analysis.

```r
files <- file.path("data", "raw_data", paste0("WaterQuality", 23:25, ".csv"))
missing_files <- files[!file.exists(files)]
if (length(missing_files)) stop("Missing files: ", paste(missing_files, collapse = ", "))
```

**3. Render the report.** Open `report/groundwater_ph.qmd` in RStudio and select **Render**, or run the following command in a **terminal** from the repository root.

```bash
quarto render report/groundwater_ph.qmd --execute-dir .
```

The report sources the scripts in order. The relative paths assume execution from the project root. Open `report/groundwater_ph.html` in a browser to view the output.

## Repository guide

| Path | Purpose |
|---|---|
| `data/raw_data/` | Original WaterQuality23.csv, WaterQuality24.csv and WaterQuality25.csv files |
| `data/cleaned_data/` | Combined and preprocessed pH records |
| `src/01_data_inspecting.R` | Data structure and quality checks |
| `src/02_data_preparation.R` | Data selection and preparation |
| `src/03_preprocessing_and_feature_engineering.R` | Preprocessing and derived variables |
| `src/04_modeling_analysis.R` | Descriptive statistics and comparisons |
| `report/` | Quarto source and rendered HTML report |
| `results/` and `figures/` | Saved summaries and plots, where generated |

## Author

**Asad Ullah Khan** · MSc Data Science and Artificial Intelligence, Newcastle University  
DSC8001 · Data Visualisation and Data Handling
