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
  
  # applied loop to check each column
  for (col in names(data)) {
    count_missing_values <- sum(is.na(data[[col]]))
    
    cat(col, ":", count_missing_values, "missing values\n")
  }
}

summarise_zero_values <- function(data){
  
  for(col in names(data)){
    counting_zero_values <- sum(is.null(data[col]))
    cat(col, ":", counting_zero_values, "null values\n")
  }
}

# calling the function to check
summary_missing_values_23 = summarise_missing_values(data_23)
summary_zero_values_23 = summarise_zero_values(data_23)

summary_missing_values_24 = summarise_missing_values(data_24)
summary_zero_values_24 = summarise_zero_values(data_24)

summary_missing_values_25 = summarise_missing_values(data_25)
summary_zero_values_25 = summarise_zero_values(data_25)



