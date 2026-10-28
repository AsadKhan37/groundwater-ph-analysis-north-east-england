library(readr)
library(dplyr)
library(ggplot2)
library(tibble)

# dataset path's
file_path_25 <- "data/raw_data/WaterQuality25.csv"
file_path_24 <- "data/raw_data/WaterQuality24.csv"
file_path_23 <- "data/raw_data/WaterQuality23.csv"

# reading dataset
data_23 = read.csv(file_path_23)
data_24 = read.csv(file_path_24)
data_25 = read.csv(file_path_25)

# declared function
# learned from source: https://cran.r-project.org/doc/manuals/r-release/R-intro.pdf 
# page 47, having example how to declare function in R

summarise_missing_values <- function(data) {
  
  results <- data.frame(
    Column = character(),
    Missing_Count = integer(),
    Missing_Percentage = numeric()
  )
  
  for (col in names(data)) {
    
    count_missing_values <- sum(is.na(data[[col]]))
    
    missing_values_percentage <- if (nrow(data) > 0) {
      (count_missing_values / nrow(data)) * 100
    } else {
      NA_real_
    }
    
    results <- rbind(
      results,
      data.frame(
        Column = col,
        Missing_Count = count_missing_values,
        Missing_Percentage = round(missing_values_percentage, 2)
      )
    )
  }
  
  return(results)
}


# function to check zero values
summarise_zero_values <- function(data) {
  
  results <- data.frame(Column = character(), Zero_Count = integer())
  
  for (col in names(data)) {
    
    # if numeric values so then it can be checked for zero
    if (is.numeric(data[[col]])) {
      
      count_zero <- sum(data[[col]] == 0, na.rm = TRUE)
      
      results <- rbind(results, data.frame(Column = col, Zero_Count = count_zero))
    }
  }
  
  return(results)
}


# Function to check empty strings
summarise_empty_values <- function(data) {
  
  results <- data.frame( Column = character(), Empty_Count = integer())
  
  for (col in names(data)) {
    
    if (is.character(data[[col]])) {
      
      count_empty <- sum(trimws(data[[col]]) == "", na.rm = TRUE)
      
      results <- rbind(results, data.frame(Column = col, Empty_Count = count_empty))
    }
  }
  
  return(results)
}

check_ph_validity <- function(data) {
  
  # Remove extra spaces from the original results
  raw_result <- trimws(as.character(data$result))
  
  # Remove < or > so we can extract the numeric value
  number_part <- sub(
    "^[<>][[:space:]]*",
    "",
    raw_result
  )
  
  # Define a pattern to check whether a value is a valid number
  number_pattern <- paste0(
    "^[+-]?([0-9]+\\.?[0-9]*|\\.[0-9]+)",
    "([eE][+-]?[0-9]+)?$"
  )
  
  # Check if the result contains a number and whether it is an exact value
  is_number <- grepl(number_pattern, number_part)
  is_exact <- grepl(number_pattern, raw_result)
  
  # Check whether the result is less than, greater than or an exact value
  operator <- case_when(
    grepl("^<", raw_result) & is_number ~ "<",
    grepl("^>", raw_result) & is_number ~ ">",
    is_exact ~ "=",
    TRUE ~ NA_character_
  )
  
  # Convert the numeric part into a number
  # Invalid values will be stored as NA
  numeric_result <- suppressWarnings(
    as.numeric(
      ifelse(is_number, number_part, NA_character_)
    )
  )
  
  # Add new columns to store the original result and its classification
  results <- data |>
    mutate(
      Result_Original = as.character(result),
      
      Result_Operator = operator,
      
      Numeric_Value = numeric_result,
      
      # Identify what type of result was recorded
      Result_Type = case_when(
        is.na(raw_result) | raw_result == "" ~ "Missing",
        
        Result_Operator == "<" ~ "Less than",
        
        Result_Operator == ">" ~ "Greater than",
        
        Result_Operator == "=" ~ "Exact numeric",
        
        grepl(
          "^trace([[:space:]]|$)",
          raw_result,
          ignore.case = TRUE
        ) ~ "Trace",
        
        grepl(
          "sample.*(sent|send|submitted).*lab",
          raw_result,
          ignore.case = TRUE
        ) ~ "Lab status",
        
        TRUE ~ "Other text"
      ),
      
      # Keep only exact numeric values for the pH analysis
      # Values with < or > are not exact measurements
      pH_Value = if_else(
        Result_Type == "Exact numeric",
        Numeric_Value,
        NA_real_
      ),
      
      # Check the pH values against the conventional range of 0 to 14
      pH_Validity = case_when(
        
        # Skip records that are not related to pH
        !as.character(determinand.notation) %in%
          c("61", "0061") ~ "Not pH",
        
        # Check exact values that fall outside the range
        Result_Type == "Exact numeric" &
          (Numeric_Value < 0 | Numeric_Value > 14) ~
          "Outside conventional range",
        
        # Exact values between 0 and 14 are within the range
        Result_Type == "Exact numeric" ~
          "Within conventional range",
        
        # Check values recorded as less than or greater than a limit
        Result_Type == "Less than" &
          Numeric_Value <= 0 ~
          "Outside conventional range (qualified)",
        
        Result_Type == "Greater than" &
          Numeric_Value >= 14 ~
          "Outside conventional range (qualified)",
        
        # We cannot confirm the exact pH for these observations
        Result_Type %in% c("Less than", "Greater than") ~
          "Qualified - exact pH unknown",
        
        # Identify missing values
        Result_Type == "Missing" ~ "Missing",
        
        # Other values need to be checked before using them
        TRUE ~ "Non-numeric - review"
      )
    )
  
  # Return the dataset with the new columns
  return(results)
}

summarise_duplicates <- function(data) {
  
  # Count total rows in the dataset
  total_rows <- nrow(data)
  
  # Check exact duplicate rows
  exact_duplicates <- sum(duplicated(data))
  
  # Check repeated observation IDs
  ids <- trimws(as.character(data$id))
  
  # Exclude missing and empty IDs
  valid_ids <- !is.na(ids) & ids != ""
  
  repeated_ids <- sum(
    duplicated(ids[valid_ids])
  )
  
  # Calculate percentage of exact duplicates
  duplicate_percentage <- if (total_rows > 0) {
    (exact_duplicates / total_rows) * 100
  } else {
    0
  }
  
  # Create a summary dataframe
  results <- data.frame(
    Total_Rows = total_rows,
    Exact_Duplicates = exact_duplicates,
    Repeated_IDs = repeated_ids,
    Duplicate_Percentage = round(duplicate_percentage, 2)
  )
  
  return(results)
}

# calling the function to check
summary_missing_values_23 = summarise_missing_values(data_23)
summary_zero_values_23 = summarise_zero_values(data_23)

summary_missing_values_24 = summarise_missing_values(data_24)
summary_zero_values_24 = summarise_zero_values(data_24)

summary_missing_values_25 = summarise_missing_values(data_25)
summary_zero_values_25 = summarise_zero_values(data_25)

# check pH validity for each year
summary_ph_validity_23 <- check_ph_validity(data_23)
summary_ph_validity_24 <- check_ph_validity(data_24)
summary_ph_validity_25 <- check_ph_validity(data_25)

# check duplicate records for each year
summary_duplicates_23 <- summarise_duplicates(data_23)
summary_duplicates_24 <- summarise_duplicates(data_24)
summary_duplicates_25 <- summarise_duplicates(data_25)