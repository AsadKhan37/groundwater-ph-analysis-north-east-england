library(readr)
library(dplyr)
library(ggplot2)
library(tibble)

path = "data/cleaned_data/combined_pH_23_25.csv"

combined_ph = read.csv(path)


# let's check again the validility of pH
combined_ph <- check_ph_validity(combined_ph)

# feature engineering to extract year only
combined_ph <- combined_ph |>
  mutate(
    Year = as.integer(
      # source https://www.rdocumentation.org/packages/base/versions/3.6.2/topics/substr
      substr(phenomenonTime, 1, 4)
    )
  )

# removing the columns that are not needed for our analysis
combined_ph <- combined_ph |>
  select(
    -id,
    -samplingPoint.samplingPointStatus,
    -phenomenonTime,
    -determinand.notation,
    -unit,
    -result,
    -Result_Original,
    -Result_Operator,
    -Numeric_Value,
    -Result_Type,
    -samplingPoint.latitude,
    -samplingPoint.longitude
  )




# Save the dataset after removing unnecessary columns
write.csv(
  combined_ph,
  "data/cleaned_data/combined_pH_23_25_preprocessed.csv",
  row.names = FALSE
)

# verifying the saved file
file.exists("data/cleaned_data/combined_pH_23_25_preprocessed.csv")
