# 📄 Article Data Scraper & Analysis in R  

## 📌 Project Overview  
This project automates the process of **scraping article data** from the *Mobile DNA Journal* website, cleaning and preprocessing the data, and performing **data analysis and visualization** to uncover trends such as:  
- Number of articles published each year  
- Top authors by number of publications  
- Most frequent keywords in articles  
- Monthly publication trends  

The workflow is divided into **4 main tasks**:  
1. **Set Up Environment** – Installing and loading necessary R libraries  
2. **Scrape Article Data** – Extracting article details like Title, Authors, Publish Date, Abstract, Keywords, etc.  
3. **Data Cleaning & Preprocessing** – Cleaning text fields, handling missing values, formatting dates, and merging yearly data  
4. **Data Analysis & Visualization** – Generating insights with bar charts and keyword analysis  

---

## 🛠️ Requirements  

Make sure you have **R** (≥ 4.0) installed along with the following libraries:  

```R
install.packages(c("httr", "rvest", "methods", "tidyr", "tidyverse", "ggplot2",
                   "dplyr", "stringr", "xml2", "tm", "tidytext", "reshape2"))
```

---

## 📂 Project Structure  

```
📦 Article-Scraper-Analysis
 ┣ 📜 articles_data_2010.csv       # Sample yearly article data
 ┣ 📜 articles_data_2011.csv
 ┣ 📜 all_articles_data.csv        # Combined data for all years
 ┣ 📜 article_scraper.R            # Main R script
 ┣ 📜 README.md                    # Project documentation
 ┗ 📊 Visualizations               # Generated plots & charts
```

---

## 🚀 How to Run  

1. **Clone the repository**  

```bash
git clone https://github.com/your-username/Article-Scraper-Analysis.git
cd Article-Scraper-Analysis
```

2. **Open the R script**  
Open `article_scraper.R` in RStudio or any R environment.  

3. **Run the tasks sequentially**:  
   - Task 1: Set up the environment  
   - Task 2: Scrape data for selected years  
   - Task 3: Clean & preprocess the data  
   - Task 4: Analyze & visualize results  

---

## 📊 Key Visualizations  

- **Yearly Trend of Publications**  
- **Top 10 Authors by Publications**  
- **Most Frequent Keywords**  
- **Monthly Publication Trends (e.g., for 2019)**  

All visualizations are created using **ggplot2** for professional-quality graphs.  

---

## 📈 Example Plots  

### Number of Articles by Year  
A bar chart showing the yearly trend of publications.  

### Top 10 Keywords  
Bar chart displaying the most frequently occurring keywords.  

---

## 🧹 Data Cleaning Details  

- Trimmed extra spaces in titles, abstracts, and keywords  
- Formatted `PublishDate` to standard Date format  
- Removed empty or NA rows  
- Combined yearly data into a single CSV for analysis  

---

