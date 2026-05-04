# Fraud Detection & Transaction Analysis

## Overview
This project analyzes a financial transactions dataset to detect fraud patterns, assess risk indicators, and generate data-driven insights. Using R, the analysis explores transaction behavior across merchant categories, transaction types, and amount thresholds to understand what distinguishes fraudulent from legitimate activity.

## Objective
To identify which transaction characteristics are most associated with fraud, and to determine whether factors like transaction amount, merchant category, or transaction type can serve as reliable fraud predictors.

## Tools Used
- R (tidyverse, janitor, ggplot2)

## Methodology
- **Data Cleaning:** Standardized column names, converted ID fields to character type, encoded categorical variables as factors, and removed missing values
- **Exploratory Data Analysis (EDA):** Summarized fraud distribution, compared transaction amounts by fraud status, and analyzed fraud rates across transaction types
- **Feature Engineering:** Created a binary fraud indicator and a high-value transaction flag (transactions ≥ $7M)
- **Visualization:** Built bar charts and boxplots to communicate fraud patterns across merchant categories and transaction types

## Key Insights
- Fraudulent transactions account for approximately **4.8% of the dataset**, indicating a significant class imbalance
- **Transaction amount shows minimal relationship with fraud** — high-value transactions (≥ $7M) do not significantly increase fraud likelihood
- **Fraud is evenly distributed across transaction types** (ATM, Online, POS), suggesting no single channel carries higher risk
- **Fraud rates across all merchant categories are consistent** (~4.6%–5.0%), indicating fraud is not concentrated in any specific industry segment

## Business Relevance
These findings have direct implications for financial risk teams:
- Rule-based fraud detection systems that flag solely on transaction amount or merchant category would be **ineffective** given the uniform distribution found
- The class imbalance (4.8% fraud rate) highlights the need for **precision-focused detection models** to minimize false positives that inconvenience legitimate customers
- Results suggest that **behavioral and temporal features** (e.g., time-of-day, transaction frequency, location changes) are more promising fraud signals — a recommendation that can guide the next phase of model development

## Dataset
`fraudshield.csv` — transactional data including transaction type, merchant category, card type, amount, and fraud label

## Future Work
- Analyze the impact of time-of-day on fraud likelihood
- Investigate international vs. domestic transaction risk
- Explore customer-level behavioral patterns and transaction frequency anomalies
