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
  
  # loop for checking each column in the data
  for (col in names(data)) {
    
    count_missing_values <- sum(is.na(data[[col]]))
    
    #condition for calculating percentage if greater
    missing_values_percentage <- if (nrow(data) > 0) {
      (count_missing_values / nrow(data)) * 100
    } 
    else {
      NA_real_
    }
    # making a summary table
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

# check the the pH column data
# Source: https://cran.r-project.org/doc/manuals/r-release/R-intro.pdf
# I also got error's and difficulty so got some helped from Chatgpt while getting error's only here
check_ph_validity <- function(data) {

  # I remove extra spaces from the result values
  raw_result <- trimws(as.character(data$result))

  # I remove < or > signs so I can convert the values into numbers
  number_part <- trimws(sub("^[<>]", "", raw_result))
  numeric_value <- suppressWarnings(as.numeric(number_part))

  # I check which values are valid numbers
  is_number <- !is.na(numeric_value) & is.finite(numeric_value)
  numeric_value[!is_number] <- NA_real_

  # I check whether the result has <, > or is an exact number
  operator <- case_when(
    startsWith(raw_result, "<") & is_number ~ "<",
    startsWith(raw_result, ">") & is_number ~ ">",
    is_number ~ "=",
    TRUE ~ NA_character_
  )

  # I add new columns to check and classify the results
  results <- data |>
    mutate(
      Result_Original = as.character(result),
      Result_Operator = operator,
      Numeric_Value = numeric_value,

      # I group the results based on their recorded values
      Result_Type = case_when(
        is.na(raw_result) | raw_result == "" ~ "Missing",
        Result_Operator == "<" ~ "Less than",
        Result_Operator == ">" ~ "Greater than",
        Result_Operator == "=" ~ "Exact numeric",

        grepl("^trace", raw_result, ignore.case = TRUE) ~ "Trace",

        grepl("sample.*(sent|send|submitted).*lab",
              raw_result, ignore.case = TRUE) ~ "Lab status",

        TRUE ~ "Other text"
      ),

      # I only use exact numbers because < and > do not give me the actual pH
      pH_Value = if_else(
        Result_Type == "Exact numeric",
        Numeric_Value,
        NA_real_
      ),

      # I check the pH values against the usual range of 0 to 14
      pH_Validity = case_when(

        # I skip measurements that are not related to pH
        !as.character(determinand.notation) %in% c("61", "0061") ~
          "Not pH",

        # I flag exact pH values that are outside the usual range
        Result_Type == "Exact numeric" &
          (Numeric_Value < 0 | Numeric_Value > 14) ~
          "Outside conventional range",

        # I mark exact pH values within the usual range
        Result_Type == "Exact numeric" ~
          "Within conventional range",

        # I check whether the reported limits are outside the usual range
        Result_Type == "Less than" & Numeric_Value <= 0 ~
          "Outside conventional range (qualified)",

        Result_Type == "Greater than" & Numeric_Value >= 14 ~
          "Outside conventional range (qualified)",

        # I keep these values separate because I do not know their exact pH
        Result_Type %in% c("Less than", "Greater than") ~
          "Qualified - exact pH unknown",

        # I mark results that have no recorded value
        Result_Type == "Missing" ~ "Missing",

        # I flag any remaining text values for further checking
        TRUE ~ "Non-numeric - review"
      )
    )

  # I return the dataset with the additional columns
  return(results)
}

# function to check duplicate records
summarise_duplicates <- function(data) {
  
  # count total rows
  total_rows <- nrow(data)
  
  # check exact duplicate rows
  exact_duplicates <- sum(duplicated(data))
  
  # check repeated IDs
  ids <- trimws(as.character(data$id))
  
  valid_ids <- !is.na(ids) & ids != ""
  
  repeated_ids <- sum(
    duplicated(ids[valid_ids])
  )
  
  # calculate duplicate percentage
  duplicate_percentage <- if (total_rows > 0) {
    (exact_duplicates / total_rows) * 100
  } else {
    0
  }
  
  # create a summary dataframe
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