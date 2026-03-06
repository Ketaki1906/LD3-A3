library(tidyverse)

# Load the dataset
df <- read.csv("pset_1_data.csv")

# ==============================================================================
# Q1. Histogram of RT distribution 
# ==============================================================================
ggplot(df, aes(x = RTlexdec)) +
  geom_histogram(bins = 40, fill = "steelblue", color = "black") +
  theme_minimal() +
  labs(title = "Q1: Distribution of RTs (All Subjects)", x = "Reaction Time", y = "Count")

# ==============================================================================
# Q2. Faceting histograms for young and old subjects 
# ==============================================================================
ggplot(df, aes(x = RTlexdec)) +
  geom_histogram(bins = 40, fill = "lightgreen", color = "black") +
  facet_wrap(~ AgeSubject) +
  theme_minimal() +
  labs(title = "Q2: Distribution of RTs by Age Group", x = "Reaction Time", y = "Count")

# ==============================================================================
# Q3. Z-scores for Young Subjects ONLY
# ==============================================================================
young_data <- df %>% filter(AgeSubject == "young")

# Calculate z-scores: (x - mean) / sd
mean_rt <- mean(young_data$RTlexdec, na.rm = TRUE)
sd_rt <- sd(young_data$RTlexdec, na.rm = TRUE)

young_data <- young_data %>%
  mutate(z_score = (RTlexdec - mean_rt) / sd_rt)

# (b) Actual percentages:
pct_above_196 <- mean(young_data$z_score > 1.96, na.rm = TRUE) * 100
pct_below_196 <- mean(young_data$z_score < -1.96, na.rm = TRUE) * 100
cat("Q3b: Actual % > 1.96:", pct_above_196, "%\n")
cat("Q3b: Actual % < -1.96:", pct_below_196, "%\n")

# (c) z-score > 3
pct_above_3 <- mean(young_data$z_score > 3, na.rm = TRUE) * 100
cat("Q3c: Actual % > 3:", pct_above_3, "%\n")

# Look at words with z-score > 3 [cite: 36]
outlier_words <- young_data %>% 
  filter(z_score > 3) %>% 
  select(Word, RTlexdec, z_score)
print(outlier_words)

# ==============================================================================
# Q4. Median vs. Mean Comparisons [cite: 37]
# ==============================================================================
# Compare RTs
cat("Q4: Mean RT:", mean(young_data$RTlexdec, na.rm = TRUE), "\n")
cat("Q4: Median RT:", median(young_data$RTlexdec, na.rm = TRUE), "\n")

# Compare NounFrequency
cat("Q4: Mean NounFreq:", mean(young_data$NounFrequency, na.rm = TRUE), "\n")
cat("Q4: Median NounFreq:", median(young_data$NounFrequency, na.rm = TRUE), "\n")

# Plot NounFrequency distribution
ggplot(young_data, aes(x = NounFrequency)) +
  geom_histogram(bins = 50, fill = "coral", color = "black") +
  theme_minimal() +
  labs(title = "Q4: Distribution of Noun Frequency")

# ==============================================================================
# Q5. T-test: 'p' words vs all other words 
# ==============================================================================
young_data <- young_data %>%
  mutate(starts_with_p = ifelse(grepl("^p", Word, ignore.case = TRUE), "P_Word", "Other"))

# Run two-sided t-test [cite: 41]
t_test_p <- t.test(RTlexdec ~ starts_with_p, data = young_data)
print(t_test_p)

# ==============================================================================
# Q6. Boxplot: Nouns vs Verbs 
# ==============================================================================
young_nv <- young_data %>% filter(WordCategory %in% c("N", "V"))

ggplot(young_nv, aes(x = WordCategory, y = RTlexdec, fill = WordCategory)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Q6: Noun vs Verb RTs")

# Check fivenum for Nouns 
noun_rts <- young_nv$RTlexdec[young_nv$WordCategory == "N"]
cat("Q6: Fivenum for Noun RTs:\n")
print(fivenum(noun_rts))

# ==============================================================================
# Q7. Bar plot with 95% Confidence Intervals
# ==============================================================================
df_summary <- young_nv %>%
  group_by(WordCategory) %>%
  summarise(
    mean_RT = mean(RTlexdec, na.rm = TRUE),
    sd_RT = sd(RTlexdec, na.rm = TRUE),
    n = n(),
    se = sd_RT / sqrt(n),
    ci_lower = mean_RT - qt(0.975, df = n - 1) * se,
    ci_upper = mean_RT + qt(0.975, df = n - 1) * se
  )

ggplot(df_summary, aes(x = WordCategory, y = mean_RT, fill = WordCategory)) +
  geom_col(width = 0.5, color = "black") +
  geom_errorbar(aes(ymin = ci_lower, ymax = ci_upper), width = 0.2) +
  theme_minimal() +
  labs(title = "Q7: Mean RT for Nouns vs Verbs (95% CI)", y = "Mean RT")

# ==============================================================================
# Q8. Boxplot showing mean RT for each initial letter 
# ==============================================================================
young_data <- young_data %>%
  mutate(InitialLetter = tolower(substr(Word, 1, 1)))

ggplot(young_data, aes(x = InitialLetter, y = RTlexdec, fill = InitialLetter)) +
  geom_boxplot(show.legend = FALSE) +
  theme_minimal() +
  labs(title = "Q8: RT by Initial Letter", x = "Initial Letter", y = "Reaction Time")

# ==============================================================================
# Q9. Compare RTs for words starting with two consonants 
# ==============================================================================
# Regex: ^ (start) followed by [^aeiouy] (not a vowel) exactly {2} times.
young_data <- young_data %>%
  mutate(two_consonants = ifelse(grepl("^[^aeiouyAEIOUY]{2}", Word), "Two_Cons", "Other"))

# T-test for significance
t_test_cons <- t.test(RTlexdec ~ two_consonants, data = young_data)
print(t_test_cons)