library(dplyr)
library(ggplot2)

ph_data = read.csv(
  "data/cleaned_data/combined_pH_23_25_preprocessed.csv"
)

# selecting valid pH measurements for our analysis
valid_ph <- ph_data |>
  filter(
    Year %in% c(2023, 2024, 2025),
    is.finite(pH_Value),
    pH_Value >= 0,
    pH_Value <= 14,
    !is.na(samplingPoint.subArea),
    !is.na(samplingPoint.notation)
  )


# calculating annual descriptive statistics
annual_ph_summary <- valid_ph |>
  group_by(Year) |>
  summarise(
    Total_Observations = n(),
    Monitoring_Locations = n_distinct(samplingPoint.notation),
    Mean_pH = round(mean(pH_Value), 2),
    Median_pH = round(median(pH_Value), 2),
    Standard_Deviation = round(sd(pH_Value), 2),
    Minimum_pH = round(min(pH_Value), 2),
    Maximum_pH = round(max(pH_Value), 2),
    .groups = "drop"
  )

# checking the annual summary
print(annual_ph_summary)


# calculating median pH for each monitoring location and year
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


# extracting the pH data of each year
ph_data_23 <- filter(site_ph_summary, Year == 2023)
ph_data_24 <- filter(site_ph_summary, Year == 2024)
ph_data_25 <- filter(site_ph_summary, Year == 2025)


# comparing pH from 2023 to 2024 at the same monitoring locations
ph_23_to_24 <- inner_join(
  ph_data_23,
  ph_data_24,
  by = c(
    "samplingPoint.subArea",
    "samplingPoint.notation"
  ),
  suffix = c("_23", "_24")
) |>
  mutate(
    Comparison = "2023 to 2024",
    pH_Difference = Median_pH_24 - Median_pH_23
  )


# comparing pH from 2024 to 2025 at the same monitoring locations
ph_24_to_25 <- inner_join(
  ph_data_24,
  ph_data_25,
  by = c(
    "samplingPoint.subArea",
    "samplingPoint.notation"
  ),
  suffix = c("_24", "_25")
) |>
  mutate(
    Comparison = "2024 to 2025",
    pH_Difference = Median_pH_25 - Median_pH_24
  )


# combining both yearly comparisons
ph_comparison <- bind_rows(
  ph_23_to_24 |>
    select(
      Comparison,
      samplingPoint.subArea,
      samplingPoint.notation,
      pH_Difference
    ),
  
  ph_24_to_25 |>
    select(
      Comparison,
      samplingPoint.subArea,
      samplingPoint.notation,
      pH_Difference
    )
)


# checking the locations where pH increased
ph_increased <- ph_comparison |>
  filter(pH_Difference > 0)


# checking the locations where pH decreased
ph_decreased <- ph_comparison |>
  filter(pH_Difference < 0)


# checking the locations where pH remained unchanged
ph_equal <- ph_comparison |>
  filter(pH_Difference == 0)


# creating a summary for both yearly comparisons
ph_change_summary <- ph_comparison |>
  group_by(Comparison) |>
  summarise(
    Matched_Locations = n(),
    
    Increased = sum(pH_Difference > 0),
    
    Decreased = sum(pH_Difference < 0),
    
    Unchanged = sum(pH_Difference == 0),
    
    .groups = "drop"
  )

# checking the final summary
print(ph_change_summary)


# verifying that all matched locations are counted
ph_change_summary |>
  mutate(
    Total = Increased + Decreased + Unchanged,
    Check = Total == Matched_Locations
  ) |>
  print()


# preparing the comparison summary for visualization
ph_plot_summary <- bind_rows(
  ph_change_summary |>
    transmute(
      Comparison,
      Change = "Increased",
      Locations = Increased
    ),
  
  ph_change_summary |>
    transmute(
      Comparison,
      Change = "Decreased",
      Locations = Decreased
    ),
  
  ph_change_summary |>
    transmute(
      Comparison,
      Change = "Unchanged",
      Locations = Unchanged
    )
)

# checking monitoring locations within the selected pH range
ph_range_summary <- site_ph_summary |>
  group_by(Year) |>
  summarise(
    Total_Locations = n(),
    
    Below_6_5 = sum(Median_pH < 6.5),
    
    Within_6_5_to_8_5 = sum(
      Median_pH >= 6.5 & Median_pH <= 8.5
    ),
    
    Above_8_5 = sum(Median_pH > 8.5),
    
    Within_Percentage = round(
      Within_6_5_to_8_5 / Total_Locations * 100, 2
    ),
    
    .groups = "drop"
  )

