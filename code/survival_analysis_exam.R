setwd("C:/Users/willo/OneDrive/Documents/MSBA Program Classes/CRM Analytics")

install.packages("tidyverse")
install.packages("ggplot2")
install.packages("car")
install.packages("dplyr")
install.packages("beanplot")
install.packages("GGally")
install.packages("survival")
install.packages("survminer")

library(survival)
library(survminer)
library(tidyverse)
library(ggplot2)
library(car)
library(dplyr)
library(beanplot)
library(GGally)

dataset1 <- read.csv('final1.csv')
#visualize the dataset
boxplot(TotalCharges ~ Contract, data = dataset1, main = "TotalCharges by 
        Contract", xlab = "Contract", ylab = "Total Charges")

# ANOVA Test
anova_result <- aov(TotalCharges ~ Contract, data = dataset1)
summary(anova_result)
#The ANOVA output indicates a statistically significant difference in 
#TotalCharges across the different Contract types 
#(F(2, 4922) = 696.4, p < 2e-16). This extremely low p-value (<0.001) suggests 
#that the variation in TotalCharges between the groups is not due to random 
#chance. The high F-value reinforces that the effect of Contract on 
#TotalCharges is substantial.
#Additionally, the large sum of squares attributed to Contract relative to the 
#residuals highlights that a significant portion of the variability in 
#TotalCharges can be explained by the type of contract customers have.


#question 2
boxplot(MonthlyCharges ~ gender, data = dataset1, main = 
          "MonthlyCharges by Gender", xlab = "Gender", ylab = "Monthly Charges")

#t test results
t_test_result <- t.test(MonthlyCharges ~ gender, data = dataset1)
t_test_result
#The t-test results indicate a statistically significant difference in 
#`MonthlyCharges` between males and females (t = 2.13, df = 4924.4, p = 0.034). 
#The mean `MonthlyCharges` for females ($65.59) is slightly higher than for 
#males ($63.76), with a 95% confidence interval for the difference in means 
#ranging from 0.14 to 3.50. Since the p-value is less than 0.05, we reject the
#null hypothesis and conclude that gender has a small but statistically 
#significant effect on `MonthlyCharges`.

#question 3
#logitistic regression model
dataset1$Retention <- ifelse(dataset1$Churn == "No", 1, 0)
logistic_model <- glm(Retention ~ tenure + MonthlyCharges + TotalCharges + 
                        Contract + InternetService, data = dataset1,
                      family = binomial)
summary(logistic_model)
#The logistic regression results show what really impacts customer retention.
#Longer tenure makes customers way more likely to stay, while higher total 
#charges seem to push them away. Contract type is a big deal—people on one-year
#or two-year contracts are way more loyal compared to those on month-to-month 
#plans. Internet service matters too: fiber optic users are less likely to 
#stick around, but those without internet service are more likely to stay. 
#Surprisingly, monthly charges don’t seem to make much of a difference. 
#Overall, focusing on long-term contracts and better understanding customer 
#preferences for internet services could be key to improving retention.

#question 4:
#a.
library(survival)
library(survminer)

#survivalanalysis
surv_obj <- Surv(dataset1$tenure, dataset1$Retention)
surv_fit <- survfit(surv_obj ~ 1, data = dataset1)

#survival curve
ggsurvplot(surv_fit, data = dataset1, main = "Overall Survival Curve",
           xlab = "Time (Tenure)", ylab = "Survival Probability")

#The overall survival curve demonstrates the probability of customer retention
#over time (measured as tenure). It follows a downward trend, indicating that 
#the likelihood of a customer staying with the company decreases as their 
#tenure increases. The survival probability begins near 1.0 and steadily 
#declines toward 0 as tenure approaches 80 months. This suggests that customer
#retention diminishes significantly over time, emphasizing the importance of
#interventions to retain long-tenured customers.

#b
#differ by gender
surv_fit_gender <- survfit(surv_obj ~ gender, data = dataset1)
ggsurvplot(surv_fit_gender, data = dataset1, main = "Survival by Gender", 
           xlab = "Time (Tenure)", ylab = "Survival Probability")

#The survival curves for male and female customers appear nearly identical, 
#with minimal differences between the two groups. Both genders follow a similar
#downward trajectory, and their retention probabilities decrease at almost the
#same rate over time. The visual similarity supports the statistical finding
#from the Cox regression that gender is not a significant predictor of customer
#retention (p = 0.874). This indicates that gender alone does not play a 
#critical role in determining whether customers stay or leave.


#c
#cox regression
cox_model <- coxph(surv_obj ~ gender + SeniorCitizen + Partner + Dependents,
                   data = dataset1)
summary(cox_model)

#The Cox regression model looks at how different factors affect customer
#retention. Gender doesn’t seem to matter much, as the coefficient for 
#`genderMale` isn’t significant (p = 0.874), meaning it doesn’t really impact
#retention. On the other hand, being a senior citizen significantly lowers the
#likelihood of staying (hazard ratio = 0.737, p < 0.001), which could be due to
#different preferences or service needs. Having a partner makes a big 
#difference, with those customers being much more likely to stay (hazard ratio
#= 0.477, p < 0.001), probably because they value stability or share services. 
#Customers with dependents are also slightly more likely to stick around
#(hazard ratio = 1.146, p < 0.001), possibly because families rely more on 
#telecom services. The model’s concordance value of 0.625 shows moderate 
#predictive accuracy, and all the key tests (likelihood ratio, Wald, and 
#log-rank) are highly significant (p < 0.001), meaning the model does a great
#job explaining retention.


#d 
# Load necessary library
library(survival)

# Clean the dataset
dataset1 <- dataset1[complete.cases(dataset1[, c("tenure", "Retention",
                                                 "Contract")]), ]
dataset1$Contract <- as.factor(dataset1$Contract)

# Check range of tenure
range(dataset1$tenure)

# Fit survival curves by Contract
surv_obj <- Surv(dataset1$tenure, dataset1$Retention)
surv_fit <- survfit(surv_obj ~ Contract, data = dataset1)

# Define a custom function to calculate RMST
calculate_rmst <- function(surv_fit, tau) {
  times <- surv_fit$time
  surv_probs <- surv_fit$surv
  
  # Restrict the time range to [0, tau]
  restricted_times <- times[times <= tau]
  restricted_probs <- surv_probs[times <= tau]
  
  # Calculate RMST using trapezoidal rule
  rmst <- sum(diff(c(0, restricted_times)) * restricted_probs)
  return(rmst)
}

# Set the time horizon (tau)
tau <- 30

# Calculate RMST for each level of Contract
rmst_results <- sapply(levels(dataset1$Contract), function(contract) {
  # Subset survival fit for the specific contract
  surv_fit_contract <- survfit(surv_obj ~ (Contract == contract),
                               data = dataset1)
  calculate_rmst(surv_fit_contract, tau)
})

# Print the RMST results
names(rmst_results) <- levels(dataset1$Contract)
print(rmst_results)

#The analysis shows the Restricted Mean Survival Time (RMST) for customer 
#retention across different contract types over a 30-month time horizon. 
#Customers on **two-year contracts** have the highest RMST at around 20.4 
#months, meaning they tend to stay with the company significantly longer 
#compared to those on **one-year contracts** (19.3 months) or **month-to-month 
#contracts** (19.0 months). This makes sense because longer contracts typically 
#signal greater commitment and stability. The slight difference between one-year
#and month-to-month contracts suggests that while shorter contracts might
#attract some loyalty, they don’t have as strong an impact as the two-year
#contracts. Overall, focusing on encouraging customers to opt for 
#longer-term plans could be a solid strategy for improving retention.


#question 5
total_charges_threshold <- quantile(dataset1$TotalCharges, 0.90, na.rm = TRUE)
monthly_charges_threshold <- quantile(dataset1$MonthlyCharges, 0.90,
                                      na.rm = TRUE)

#filter the data for customers in the top 10% for both
top_10_both <- dataset1[dataset1$TotalCharges > total_charges_threshold & 
                          dataset1$MonthlyCharges > monthly_charges_threshold, ]

#count how many are in the top 10% for both
num_top_10_both <- nrow(top_10_both)
num_top_10_both
#There are 300 customers who land in the top 10% for both `TotalCharges` and
#`MonthlyCharges`. These are likely the high rollers of the customer 
#base—people with high overall spending and expensive monthly plans. 
#They probably have longer tenures, premium services, or a lot of add-ons 
#that drive up their charges. This group is super important for revenue, 
#so focusing on keeping them happy and maybe even upselling them could be
#a great strategy.


#dataset two
#part a
install.packages('arules')
library(arules)
dataset2 <- read.csv('Online Retail.csv')

transaction_data <- as(split(dataset2$StockCode, dataset2$InvoiceNo),
                       "transactions")

summary(transaction_data)
#The transaction data gives some interesting insights into what’s going on 
#with customer purchases. There are 25,900 transactions and 4,070 unique items,
#but the matrix is super sparse, with most transactions only including a small
#number of items. The most popular product is `85123A`, which shows up 2,246 
#times, followed by `22423` and `85099B`. Transaction sizes are all over the 
#place—5,894 transactions only have one item, while the median size is 10 
#items, and the average is about 20.5. The biggest transaction is massive,
#with 1,110 items, which is probably a bulk or wholesale purchase. It’s 
#clear there are different kinds of customers, from single-item buyers to big 
#spenders. Those top-selling items seem to drive a lot of sales, making them 
#key for exploring cross-selling or bundling opportunities in the next steps.

#part b
item_frequency <- itemFrequency(transaction_data, type = "absolute")

#top 20 most purchased products
top_20_products <- sort(item_frequency, decreasing = TRUE)[1:20]

#top 20 products
print(top_20_products)

#bar plot of the top 20 products
barplot(top_20_products, main = "Top 20 Most Frequently Purchased Products",
        xlab = "StockCode", ylab = "Frequency", las = 2, col = "blue")
#Looking at the top 20 most frequently purchased products gives a pretty clear
#idea of what customers are buying the most. The top product, `85123A`, was 
#bought 2,246 times, followed by `22423` (2,172 purchases) and `85099B` 
#(2,135 purchases). These items clearly dominate the dataset and are probably
#staples or super popular with customers. Other products, like `47566` and 
#`20725`, are also big sellers, with over 1,600 purchases each.

#The bar plot shows a big drop-off in frequency after the top few items, making
#it obvious that a small number of products drive most of the sales. These top
#products are definitely worth digging into further to see if they’re good for
#cross-selling or driving larger basket sizes. They’re also great candidates 
#for promotions or marketing campaigns since they already have a strong appeal.
#Understanding what makes these items so popular could help boost sales even
#more.

#part c
rules <- apriori(transaction_data, parameter = list(supp = 0.005,
                                                    conf = 0.8, maxlen = 5))

#rules by lift and get the top 20

top_20_lift <- head(sort(rules, by = "lift"), 20)

#the top 20 rules by lift

inspect(top_20_lift)
#The top 20 rules sorted by lift reveal strong product associations, with 
#lift values ranging from 106.53 to 112.12. For example, `{22916, 22917, 22918,
#22919} => {22921}` shows customers buying the `lhs` are 112 times more likely
#to also buy `22921`. Confidence levels are high, mostly above 85%, meaning 
#these relationships are very reliable. While the support values are low 
#(0.6% to 0.71%), the high lift and confidence make these combos significant. 

#Items like `22921` frequently appear in the `rhs`, suggesting it’s a 
#key product often purchased with related items like `22916`, `22917`, and
#`22918`. These insights highlight opportunities for bundling, cross-selling, 
#and targeted promotions to encourage customers to buy these items together.
#Overall, these rules can help optimize sales strategies and improve customer
#engagement.
summary(rules)

#part d
#rules by confidence and get the top 20
top_20_confidence <- head(sort(rules, by = "confidence"), 20)

#the top 20 rules by confidence

inspect(top_20_confidence)
#The top 20 rules sorted by confidence show extremely reliable product
#relationships, with most having a confidence of 1, meaning the `rhs` is
#always purchased with the `lhs`. For example, `{21992, 85131D} => {DOT}`
#highlights `DOT` as a key product frequently paired with others. Its lift 
#values around 36.48 confirm these combos happen far more often than by chance.
#While support values are relatively low (0.5% to 0.65%), the high confidence
#makes these relationships stand out.

#`DOT` clearly drives sales and is perfect for bundling with its associated 
#items. Strong pairings, like `{22916, 22917, 22919, 22921} => {22918}`, also
#suggest great cross-selling opportunities. These insights can guide bundling,
#promotions, and product placement to boost sales efficiently.

#part e
install.packages('arulesViz')
library(arulesViz)

#attempt to plot
plot(top_20_lift, 
     method = "graph", 
     engine = "htmlwidget", 
     shading = "lift",
     igraphLayout = "layout_nicely")
#The graph of the top 20 rules by lift highlights key opportunities. Central 
#nodes act as hubs, representing frequently purchased products that drive 
#sales, while dense clusters show groups of items often bought together. 
#Outliers on the edges suggest niche or unique associations. The main focus 
#should be on promoting the central, highly connected products and bundling 
#items in the clusters to increase cart size. Outliers could be used to target 
#niche customer needs or seasonal trends, providing clear strategies for 
#boosting sales.

