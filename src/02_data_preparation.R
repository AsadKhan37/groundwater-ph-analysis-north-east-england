library(readr)
library(dplyr)
library(ggplot2)
library(tibble)

file_path_25 <- "data/raw_data/WaterQuality25.csv"
file_path_24 <- "data/raw_data/WaterQuality24.csv"
file_path_23 <- "data/raw_data/WaterQuality23.csv"

# Reading the csv files and storing in variable
raw_data_25 <- read.csv(file_path_25)
raw_data_24 <- read.csv(file_path_24)
raw_data_23 <- read.csv(file_path_23)

# First five row's of each dataset data
head(raw_data_23)
head(raw_data_24)
head(raw_data_25)

# let's check the unique values in each column's
unique_region_23 = unique(raw_data_23$samplingPoint.region)
unique_area_23 = unique(raw_data_23$samplingPoint.area)
unique_subarea_23 = unique(raw_data_23$samplingPoint.subArea)

unique_region_24 = unique(raw_data_24$samplingPoint.region)
unique_area_24 = unique(raw_data_24$samplingPoint.area)
unique_subarea_24 = unique(raw_data_24$samplingPoint.subArea)

unique_region_25 = unique(raw_data_25$samplingPoint.region)
unique_area_25 = unique(raw_data_25$samplingPoint.area)
unique_subarea_25 = unique(raw_data_25$samplingPoint.subArea)

# Creating a table containing unique geographical values
geographic_summary <- tibble(
  Year = c(2023, 2024, 2025),
  
  Region = c(
    paste(unique_region_23, collapse = ", "),
    paste(unique_region_24, collapse = ", "),
    paste(unique_region_25, collapse = ", ")
  ),
  
  Area = c(
    paste(unique_area_23, collapse = ", "),
    paste(unique_area_24, collapse = ", "),
    paste(unique_area_25, collapse = ", ")
  ),
  
  Sub_Area = c(
    paste(unique_subarea_23, collapse = ", "),
    paste(unique_subarea_24, collapse = ", "),
    paste(unique_subarea_25, collapse = ", ")
  )
)

# let's view the table
View(geographic_summary)

# now let's filter a specific area data
selected_area <- "NORTH EAST - NORTHUMBERLAND DURHAM AND TEES"
selected_subarea <- "GROUNDWATER - NORTH EAST AREA"

# now want to extract the specific area and sub area data
# error showed where i installed R6, after installing reload
filtered_data_23 = filter(raw_data_23, raw_data_23$samplingPoint.subArea == selected_subarea)
filtered_data_24= filter(raw_data_24, raw_data_24$samplingPoint.subArea == selected_subarea)
filtered_data_25 = filter(raw_data_25, raw_data_25$samplingPoint.subArea == selected_subarea)

# now storing result's in table unfiltered vs filtered
filtered_data_table = tibble(
  Year = c(2023, 2024, 2025),
  Unfiltered_data_total_rows = c(
    nrow(raw_data_23),
    nrow(raw_data_24),
    nrow(raw_data_25)
  ),
  Filtered_data_rows = c(
    nrow(filtered_data_23),
    nrow(filtered_data_24),
    nrow(filtered_data_25)
  )
)

View(filtered_data_table)


unique(filtered_data_23$determinand.notation)

# now, I have to filter the data to extract the pH notation data
filtered_pH_23 = filter(filtered_data_23, filtered_data_23$determinand.notation == 61 | filtered_data_23$determinand.notation == 0061)
filtered_pH_24 = filter(filtered_data_24, filtered_data_24$determinand.notation == 61 | filtered_data_24$determinand.notation == 0061)
filtered_pH_25 = filter(filtered_data_25, filtered_data_25$determinand.notation == 61 | filtered_data_25$determinand.notation == 0061)

# now storing result's in table 
filtered_data_notation = tibble(
  Year = c(2023, 2024, 2025),
  Unfiltered_data_total_rows = c(
    nrow(filtered_data_23),
    nrow(filtered_data_24),
    nrow(filtered_data_25)
  ),
  Filtered_data_rows = c(
    nrow(filtered_pH_23),
    nrow(filtered_pH_24),
    nrow(filtered_pH_25)
  )
)

View(filtered_data_notation)

# want to save the table's in results dir
write.csv(
  geographic_summary,
  "results/tables/geographic_summary.csv"
)

write.csv(
  filtered_data_table,
  "results/tables/filtered_sub_area_wise_table_summary.csv"
)

write.csv(
  filtered_data_notation,
  "results/tables/filtered_deter_notation_table_summary.csv"
)

# now saving the final data we needed
pH_data_23_to_25 = dplyr::bind_rows(
  filtered_pH_23,
  filtered_pH_24,
  filtered_pH_25
)

write.csv(
  pH_data_23_to_25,
  "data/cleaned_data/combined_pH_23_25.csv",
  row.names = FALSE
)

# verify the data we saved

nrow(pH_data_23_to_25) ==
  nrow(filtered_pH_23) +
  nrow(filtered_pH_24) +
  nrow(filtered_pH_25)
