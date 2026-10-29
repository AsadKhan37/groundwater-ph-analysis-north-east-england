library(dplyr)
library(ggplot2)

ph_data = read.csv("data/cleaned_data/combined_pH_23_25_preprocessed.csv")

# extract the pH data of each year
ph_data_23 = filter(ph_data, Year == 2023)
ph_data_24 = filter(ph_data, Year == 2024)
ph_data_25 = filter(ph_data, Year == 2025)


# selecting exact and valid pH measurements for comparison
valid_ph <- ph_data |>
  filter(Result_Type == "Exact numeric", pH_Validity == "Within conventional range",
    is.finite(pH_Value),
    !is.na(samplingPoint.subArea),
    !is.na(samplingPoint.notation)
  )


# calculating the median pH of each monitoring location per year
site_ph_summary <- valid_ph |>
  group_by(
    Year,
    samplingPoint.subArea,
    samplingPoint.notation
  ) |>
  summarise(
    Median_pH = median(pH_Value),
    .groups = "drop"
  )


# extracting 2023 pH data as our reference year
ph_2023 <- site_ph_summary |>
  filter(Year == 2023) |>
  select(
    samplingPoint.subArea,
    samplingPoint.notation,
    pH_2023 = Median_pH
  )


# extracting 2024 and 2025 pH data for comparison
ph_next_years <- site_ph_summary |>
  filter(Year %in% c(2024, 2025)) |>
  rename(
    pH_Compared = Median_pH
  )


# comparing pH only when the sub-area and location match
ph_comparison <- inner_join(
  ph_2023,
  ph_next_years,
  by = c(
    "samplingPoint.subArea",
    "samplingPoint.notation"
  )
) |>
  mutate(
    pH_Difference = pH_Compared - pH_2023
  )


# counting locations where pH increased
ph_increased <- ph_comparison |>
  filter(pH_Difference > 0)


# counting locations where pH decreased
ph_decreased <- ph_comparison |>
  filter(pH_Difference < 0)


# counting locations where pH remained equal
ph_equal <- ph_comparison |>
  filter(pH_Difference == 0)


# checking the results
nrow(ph_increased)
nrow(ph_decreased)
nrow(ph_equal)