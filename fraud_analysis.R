# Fraud Detection & Transaction Analysis
# Author: Jessica Arthur
# Description:
# This project analyzes transactional data to identify fraud patterns,
# assess risk indicators, and generate insights for decision-making.


# 1. Libraries
library(tidyverse)
library(janitor)


# 2. Data Loading & Overview
fraud_data <- read_csv("data/fraudshield.csv")

glimpse(fraud_data)
summary(fraud_data)
colSums(is.na(fraud_data))


# 3. Data Cleaning

# 3.1 Clean column names
fraud_data <- fraud_data %>%
  clean_names()

names(fraud_data)

# 3.2 Convert ID columns to character
fraud_data <- fraud_data %>%
  mutate(
    transaction_id = as.character(transaction_id),
    customer_id = as.character(customer_id),
    merchant_id = as.character(merchant_id),
    device_id = as.character(device_id)
  )

# 3.3 Convert categorical variables to factors
fraud_data <- fraud_data %>%
  mutate(
    fraud_label = as.factor(fraud_label),
    is_international_transaction = as.factor(is_international_transaction),
    is_new_merchant = as.factor(is_new_merchant),
    unusual_time_transaction = as.factor(unusual_time_transaction),
    transaction_type = as.factor(transaction_type),
    merchant_category = as.factor(merchant_category),
    card_type = as.factor(card_type)
  )

# 3.4 Remove missing values
fraud_data <- fraud_data %>%
  drop_na()

# Confirm cleaned dataset
nrow(fraud_data)
glimpse(fraud_data)

# Note:
# Data structure was already consistent, so minimal additional transformation was required.


# 4. Exploratory Data Analysis

# 4.1 Fraud label distribution
summary(fraud_data$fraud_label)

# 4.2 Transaction amount statistics by fraud label
fraud_data %>%
  group_by(fraud_label) %>%
  summarise(
    count = n(),
    mean_amount = mean(transaction_amount_in_million),
    median_amount = median(transaction_amount_in_million),
    min_amount = min(transaction_amount_in_million),
    max_amount = max(transaction_amount_in_million)
  )

# 4.3 Transaction type distribution by fraud label
fraud_data %>%
  group_by(transaction_type, fraud_label) %>%
  summarise(count = n(), .groups = "drop") %>%
  arrange(transaction_type)


# Visualizations are used to better understand fraud patterns
# and communicate insights effectively.

# 5. Visualization

# 5.1 Fraud vs Normal transactions
fraud_counts <- fraud_data %>%
  group_by(fraud_label) %>%
  summarise(count = n()) %>%
  mutate(proportion = round(count / sum(count) * 100, 1))

ggplot(fraud_counts, aes(x = fraud_label, y = count, fill = fraud_label)) +
  geom_bar(stat = "identity") +
  geom_text(aes(label = paste0(proportion, "%")), vjust = -0.5, size = 4) +
  labs(
    title = "Fraud vs Normal Transactions",
    x = "Transaction Label",
    y = "Count",
    fill = "Transaction Label"
  ) +
  theme_minimal()

# 5.2 Transaction amount by fraud label
ggplot(fraud_data, aes(x = fraud_label, y = transaction_amount_in_million, fill = fraud_label)) +
  geom_boxplot() +
  labs(
    title = "Transaction Amount by Fraud Status",
    x = "Transaction Label",
    y = "Transaction Amount (in Millions)",
    fill = "Transaction Label"
  ) +
  theme_minimal()

# 5.3 Fraud by transaction type
fraud_by_type <- fraud_data %>%
  group_by(transaction_type, fraud_label) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(transaction_type) %>%
  mutate(proportion = round(count / sum(count) * 100, 1))

ggplot(fraud_by_type, aes(x = transaction_type, y = proportion, fill = fraud_label)) +
  geom_bar(stat = "identity", position = "dodge") +
  geom_text(
    aes(label = paste0(proportion, "%")),
    position = position_dodge(width = 0.9),
    vjust = -0.5,
    size = 3
  ) +
  labs(
    title = "Fraud Rate by Transaction Type",
    x = "Transaction Type",
    y = "Proportion (%)",
    fill = "Transaction Label"
  ) +
  theme_minimal()


# 6. Feature Engineering

# 6.1 Binary fraud indicator
fraud_data <- fraud_data %>%
  mutate(is_fraud = ifelse(fraud_label == "Fraud", 1, 0))

# 6.2 Create transaction amount category (High vs Normal)
fraud_data <- fraud_data %>%
  mutate(high_amount = ifelse(transaction_amount_in_million >= 7, "High", "Normal"))

fraud_data %>%
  select(fraud_label, is_fraud, transaction_amount_in_million, high_amount) %>%
  head(10)


# 7. Fraud Analysis & Ranking

# 7.1 Fraud rate by merchant category
fraud_by_merchant <- fraud_data %>%
  group_by(merchant_category) %>%
  summarise(
    total_transactions = n(),
    fraud_transactions = sum(is_fraud),
    fraud_rate = round(fraud_transactions / total_transactions * 100, 1)
  ) %>%
  arrange(desc(fraud_rate))

print(fraud_by_merchant, width = Inf)


# 8. Additional Visualizations

# 8.1 Fraud rate by merchant category
ggplot(fraud_by_merchant,
       aes(x = reorder(merchant_category, fraud_rate),
           y = fraud_rate,
           fill = merchant_category)) +
  geom_bar(stat = "identity") +
  geom_text(aes(label = paste0(fraud_rate, "%")),
            hjust = -0.2,
            size = 3.5) +
  coord_flip() +
  labs(
    title = "Fraud Rate by Merchant Category",
    x = "Merchant Category",
    y = "Fraud Rate (%)",
    fill = "Merchant Category"
  ) +
  theme_minimal()

# 8.2 Fraud rate by transaction amount category
fraud_by_amount <- fraud_data %>%
  group_by(high_amount) %>%
  summarise(
    total_transactions = n(),
    fraud_transactions = sum(is_fraud),
    fraud_rate = round(fraud_transactions / total_transactions * 100, 1)
  )

ggplot(fraud_by_amount, aes(x = high_amount, y = fraud_rate, fill = high_amount)) +
  geom_bar(stat = "identity") +
  geom_text(aes(label = paste0(fraud_rate, "%")),
            vjust = -0.5,
            size = 4) +
  labs(
    title = "Fraud Rate by Transaction Amount Category",
    x = "Transaction Amount Category",
    y = "Fraud Rate (%)",
    fill = "Amount Category"
  ) +
  theme_minimal()

# These findings suggest that fraud is not strongly driven by transaction amount or type,
# indicating that more advanced behavioral or temporal factors may be required for effective detection.

# 9. Key Findings

# Key Observations:
# 1. Fraudulent transactions represent ~4.8% of the dataset (class imbalance).
# 2. Transaction amount shows minimal relationship with fraud occurrence.
# 3. Fraud is evenly distributed across transaction types (ATM, Online, POS).
# 4. Fraud rates across merchant categories are consistent (~4.6%–5.0%).
# 5. High-value transactions do not significantly increase fraud likelihood.

# Future Exploration:
# - Impact of time-of-day on fraud likelihood
# - Customer fraud history and behavioral patterns
# - International vs domestic transaction risk
# - Transaction frequency and location changes
