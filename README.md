# Detecting Fake Online Reviews: A Statistical Approach

This repository contains the R code used for the statistical analysis presented in the article *Detecting Fake Online Reviews: A Statistical Approach*.

The study examines rating patterns in Amazon product reviews and investigates whether statistical characteristics of rating distributions are associated with the prevalence of reviews from flagged reviewer accounts.

## Dataset

The analysis uses a public Amazon review dataset collected during 2019–2020.

- **Total reviews:** 381,734
- **Products:** 3,389
- **Reviews from flagged accounts:** 57,667 (15.1%)

The classification variable `reviewer_classified_fake` identifies reviewer accounts flagged by the classification model. These flags apply to reviewer accounts, not individual reviews, and should not be treated as independently verified evidence that every review from a flagged account is fraudulent.

The remaining accounts are classified as `other`.

The dataset focuses on products associated with fake-review activity and is therefore not representative of all Amazon reviews.

## Analysis

The R script performs the following analyses:

1. **Rating distributions by reviewer type:** Compares the mean, variance, skewness, entropy and proportion of five-star ratings between flagged and other reviewers.

2. **Product-level analysis:** Examines the relationship between the proportion of flagged reviews and rating characteristics calculated using non-flagged reviews only. Products with fewer than 30 non-flagged reviews are excluded. Spearman's rank correlation is used to measure the associations.

3. **Comparison of two products:** Compares the rating distributions of two products with similar overall average ratings but different proportions of flagged reviews.

4. **Sample size and uncertainty:** Examines how the width of 95% confidence intervals for mean ratings varies with the number of reviews. Product-level intervals are calculated using the t-distribution.

## Files

- `fake_review.R` – R script containing the statistical analysis and figure generation.
- `README.md` – Description of the project and instructions for running the analysis.

The script generates four figures:

- `Figure1.png` – Rating distributions by reviewer type.
- `Figure2.png` – Product-level entropy and skewness across flagged-review groups.
- `Figure3.png` – Rating distributions of two selected products.
- `Figure4.png` – Relationship between sample size and confidence interval width.

## Requirements

The analysis uses base R functions and does not require additional packages.

## Running the Analysis

1. Download or clone this repository.
2. Place the dataset file `public_reviews_dataset_cleaned.csv` in the working directory.
3. Open `fake_review.R` in R or RStudio.
4. Set the working directory to the folder containing the dataset, or modify the file-loading command accordingly.
5. Run the script.

The four figures will be saved as PNG files in the working directory.

## Notes

The two products used in the product comparison are identified in the script by their original Amazon ASINs. The labels Product A and Product B are used in the article for presentation.

The analysis identifies statistical associations and unusual rating patterns; it does not independently establish whether a particular review is fraudulent.

## Data Source

Hollenbeck, B. (2026). *Fake reviews data*. GitHub.
