#Task 1:Set Up Your R Environment
#Installing and loading the required libraries that will be used in this project
library(httr)      # Used for HTTP requests like GET and POST.
library(rvest)     # Used for web scraping and HTML parsing.
library(methods)   # Supports method and class definitions in R.
library(tidyr)     # Used for data tidying and handling missing values.
library(tidyverse) # Collection of packages for data manipulation and visualization.
library(ggplot2)   # Used for creating graphical data visualizations.
library(dplyr)     # Used for data manipulation and transformation.
library(stringr)   # Used for string manipulation and regular expressions.
library(xml2)      # Used for reading and writing XML files.
library(tm)        # Provides a framework for text mining.
library(tidytext)  # Used for text mining within the tidyverse ecosystem.
library(reshape2)  # Used for reshaping data between wide and long formats.
#-------------------------------------------------------------------------------
#Task 2: Scraping Article Data
#Defining a function that would scrape article data from journal. Specifically 
#given an input year, the objective is to extract all articles published in that
#year from a journal by extracting the following 7 fields for each article:
# Title,Authors,Correspondence Author,Correspondence Author's Email,Publish Date,
#Abstract,Keywords.

# Function to calculate volume from year. The website is sorted based on volumes.
#Each year is mapped to volume numbers from 1 to 15 starting from 2010 to 2024
get_volume_from_year <- function(year) {
  base_year <- 2010
  return(year - base_year + 1)
}

# Function to scrape article data for a given year. This function returns a data
#frame of 7 columns which are required from the articles

# Function to scrape data for a single article
scrape_article_data <- function(url) {
    article_page <- read_html(url)
    
    title <- article_page %>% html_node(".c-article-title") %>% html_text()
    authors <- article_page %>% html_nodes(".c-article-author-list__item a[data-test='author-name']") %>% html_text(trim = TRUE) %>%  paste(collapse = ", ")
    correspondence_author <- article_page %>% html_node("#corresp-c1") %>% html_text(trim = TRUE)
    correspondence_author_email <- article_page %>% html_node("#corresponding-author-list a") %>%html_attr("href") %>% gsub("mailto:", "", .)
    publish_date <- article_page %>% html_node(".c-bibliographic-information__list-item:contains('Published')") %>% html_text() %>% str_match("\\d{2}\\s\\w+\\s\\d{4}")
    abstract <- article_page %>% html_node(".c-article-section__content") %>% html_text()
    keywords <- article_page %>% html_nodes(".c-article-subject-list__subject a") %>% html_text() %>% paste(collapse = ", ")
    
    return(data.frame(
      Title = title,
      Authors = authors,
      CorrespondenceAuthor = correspondence_author,
      CorrespondenceAuthorEmail = correspondence_author_email,
      PublishDate = publish_date,
      Abstract = abstract,
      Keywords = keywords,
      stringsAsFactors = FALSE
    ))
}

scrape_articles_by_year <- function(year) {
  volume <- get_volume_from_year(year)
  base_url <- "https://mobilednajournal.biomedcentral.com/articles?tab=keyword&searchType=journalSearch&sort=PubDate"
  all_articles <- list()
  
  for (page_number in 1:2) {
    year_url <- paste0(base_url, "&volume=", volume, "&page=", page_number)
    page <- read_html(year_url)
    
    # Extract article links for the current page
    article_links <- page %>%
      html_nodes(".c-listing__title a") %>%
      html_attr("href") %>%
      paste0("https://mobilednajournal.biomedcentral.com", .)
    
    # If no article links are found, move to the next iteration
    if (length(article_links) == 0) {
      next
    }
    
    # Scrape data for all articles on the current page
    articles_data <- lapply(article_links, scrape_article_data) %>% bind_rows()
    all_articles[[page_number]] <- articles_data
  }
  
  # Combine all articles from both pages
  articles_data <- bind_rows(all_articles)
  
  # Write to a CSV file
  filename <- paste0("articles_data_", year, ".csv")
  write.csv(articles_data, filename, row.names = FALSE)
  
  return(articles_data)
}

#We call the function to scrape the data for each year. This returns the required
#7 columns and saves this data to a csv file in our directory
scrape_articles_by_year(2010)
scrape_articles_by_year(2011)
scrape_articles_by_year(2012)
scrape_articles_by_year(2013)
scrape_articles_by_year(2014)
scrape_articles_by_year(2015)
scrape_articles_by_year(2016)
scrape_articles_by_year(2017)
scrape_articles_by_year(2018)
scrape_articles_by_year(2019)
scrape_articles_by_year(2020)
scrape_articles_by_year(2021)
scrape_articles_by_year(2022)
scrape_articles_by_year(2023)
scrape_articles_by_year(2024)
#-------------------------------------------------------------------------------
#Task 3: Data Cleaning and Pre-processing
# Check the structure and summary of the data
data <- read.csv("articles_data_2019.csv", stringsAsFactors = FALSE)
str(data)
summary(data)
# Defining a function to clean the keywords column
clean_keywords <- function(keyword_string) {
  # Split the keywords by comma, trim each keyword, and then collapse back with comma
  cleaned_keywords <- keyword_string %>%
    str_split(",") %>%    # Split the keywords by comma
    unlist() %>%          # Convert the list to a vector
    str_trim() %>%        # Trim white spaces from each keyword
    paste(collapse = ", ") # Collapse the keywords back into a single string with comma separation
  return(cleaned_keywords)
}
# Function to clean text by removing leading and trailing spaces
clean_text <- function(text) {
  cleaned_text <- str_trim(text)  # Trims both leading and trailing spaces
  return(cleaned_text)
}
# Function to clean the abstract column
clean_abstract <- function(abstract) {
  # Replace "Background" at the start of the string with "Background: "
  cleaned_abstract <- str_replace(abstract, "^Background", "Background: ")
  return(cleaned_abstract)
}
# Function to load a CSV file, clean the data, add a year column, and format the PublishDate
read_and_add_year <- function(year) {
  file_name <- paste0("articles_data_", year, ".csv")
  df <- read.csv(file_name)
  # Removing rows with NA values
  df <- df[rowSums(is.na(df) | df == "") != ncol(df), ]
  # Cleaning the keywords column
  df$Keywords <- sapply(df$Keywords, clean_keywords)
  # Cleaning the keywords column
  df$Title <- sapply(df$Title, clean_text)
  # Cleaning the Abstract column
  df$Abstract <- sapply(df$Abstract, clean_abstract)
  df$Abstract <- sapply(df$Abstract, clean_text)
  # Ensuring the Publish Date is in Date format
  df$PublishDate <- as.Date(df$PublishDate, format="%d %B %Y")
  # Add the year column
  df$Year <- year
  return(df)
}
# Combine all CSV files into one
all_years <- 2010:2024
combined_data <- map_dfr(all_years, read_and_add_year)
# Save the combined data to a new CSV file
write.csv(combined_data, "all_articles_data.csv", row.names = FALSE)
#-------------------------------------------------------------------------------
#Task 4: Data Analysis and Visualization
# Count the number of articles per year
articles_count <- combined_data %>%
  group_by(Year) %>%
  summarise(Number_of_Articles = n())
#Plotting a bar graph showing yearly trend of articles published
ggplot(articles_count, aes(x = Year, y = Number_of_Articles)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  geom_text(aes(label = Number_of_Articles), vjust = -0.5, color = "black") +
  theme_minimal() +
  labs(title = "Number of Articles by Year",
       x = "Year",
       y = "Number of Articles") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))  # Rotate the x-axis labels for better readability

#Top 10 Authors by No. of publications
data <- read.csv("all_articles_data.csv")
# Assuming authors are separated by commas in the Authors column
author_data <- data %>%
  select(Authors) %>%
  unnest_tokens(author, Authors, token = "regex", pattern = ",\\s*") %>%
  group_by(author) %>%
  summarise(publications = n()) %>%
  top_n(10, publications) %>%
  arrange(desc(publications))
ggplot(author_data, aes(x = reorder(author, -publications), y = publications)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  geom_text(aes(label = publications), position = position_stack(vjust = 0.5), hjust = 1.1) +
  coord_flip() +  # Flip coordinates for a horizontal bar chart
  theme_minimal() +
  labs(title = "Top 10 Authors by Number of Publications",
       x = "Author",
       y = "Number of Publications")

#Since 2019 has highest no. of publications (53), we deep dive further into the data
data <- read.csv("articles_data_2019.csv")
#plotting the number of articles in each month
data$PublishDate <- as.Date(data$PublishDate, format = "%d %B %Y")
data$MonthYear <- format(data$PublishDate, "%b %Y")
month_year_counts <- table(data$MonthYear)
month_year_df <- as.data.frame(month_year_counts)
names(month_year_df) <- c("MonthYear", "Frequency")
month_year_df$MonthYear <- factor(month_year_df$MonthYear, levels = month_year_df$MonthYear[order(as.Date(paste("01", month_year_df$MonthYear), format="%d %b %Y"))])
ggplot(data = month_year_df, aes(x = MonthYear, y = Frequency)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  geom_text(aes(label = Frequency), position = position_stack(vjust = 0.5), hjust = 1.1) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(x = "Month and Year", y = "Number of Articles", title = "Articles Published per Month and Year")

# Concatenate all keywords into a single string, then split into individual keywords
keywords_combined <- paste(data$Keywords, collapse = ", ")
keywords_list <- unlist(strsplit(keywords_combined, ", "))
# Remove empty strings from the list
keywords_list <- keywords_list[keywords_list != ""]
# Create a data frame of keywords and their frequencies
keywords_df <- as.data.frame(table(keywords_list))
# Rename the columns for clarity
colnames(keywords_df) <- c("Keyword", "Frequency")
# Order the data frame by frequency in descending order
keywords_df <- keywords_df[order(-keywords_df$Frequency),]
# View the top keywords
# Select the top 10 most frequent keywords for visualization
top_keywords_df <- head(keywords_df, 10)
# Generate a bar plot
ggplot(top_keywords_df, aes(x=reorder(Keyword, Frequency), y=Frequency)) +
  geom_bar(stat="identity", fill="salmon") +
  geom_text(aes(label = Frequency), position = position_stack(vjust = 0.5), hjust = 1.1) +
  coord_flip() +
  xlab("Keywords") +
  ylab("Frequency") +
  ggtitle("Top 10 Most Frequent Keywords in the Articles in 2019")

# Splitting authors and creating a long format dataframe
authors_split <- strsplit(data$Authors, ", ")
authors_long <- stack(setNames(authors_split, seq_along(authors_split)))
# Counting publications per author
author_counts <- as.data.frame(table(authors_long$values))
colnames(author_counts) <- c("Author", "Publications")
# Sorting by the number of publications
author_counts <- author_counts[order(-author_counts$Publications),]
# Taking the top 10 authors for visualization
top_authors_df <- head(author_counts, 10)
# Creating a bar chart
ggplot(top_authors_df, aes(x=reorder(Author, Publications), y=Publications)) +
  geom_bar(stat="identity", fill="skyblue") +
  geom_text(aes(label = Publications), position = position_stack(vjust = 0.5), hjust = 1.1) +  
  coord_flip() +
  xlab("Authors") +
  ylab("Number of Publications") +
  ggtitle("Top 10 Authors by Number of Publications in 2019")
#-------------------------------------------------------------------------------
#Task 5: We have created a presentation based on this code and clearly presented
#the visualizations.








