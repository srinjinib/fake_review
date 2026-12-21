# Detecting Fake Online Reviews: A Statistical Approach

setwd("D:/STUDENT/article")

d <- read.csv("public_reviews_dataset_cleaned.csv", stringsAsFactors = FALSE)
d$flag <- as.logical(d$reviewer_classified_fake)  # review from a flagged account
d$rating <- d$review_rating

skewness <- function(x) {
  m <- mean(x)
  s2 <- mean((x - m)^2)
  if (s2 == 0) return(NA_real_)
  mean((x - m)^3) / s2^1.5
}
shares <- function(x) as.numeric(table(factor(x, levels = 1:5))) / length(x)
entropy <- function(x) {
  p <- shares(x)
  p <- p[p > 0]
  -sum(p * log2(p))
}
summ <- function(x) c(n = length(x), mean = mean(x), variance = var(x),
                      skewness = skewness(x), entropy = entropy(x),
                      five = mean(x == 5))

# 1. Overview
cat("Reviews:", nrow(d), "\n")
cat("Products:", length(unique(d$asin)), "\n")
cat("Flagged reviews:", sum(d$flag), "(", round(100 * mean(d$flag), 1), "%)\n")

# 2. Flagged versus other reviews (Table 1, Figure 1)
print(round(rbind(Flagged = summ(d$rating[d$flag]),
                  Other = summ(d$rating[!d$flag])), 3))
props <- rbind(Flagged = shares(d$rating[d$flag]),
               Other = shares(d$rating[!d$flag]))

png("Figure1.png", width = 2400, height = 1600, res = 300)
barplot(100 * props, beside = TRUE, col = c("black", "white"),
        names.arg = 1:5, ylim = c(0, 100),
        xlab = "Star rating", ylab = "Percentage of reviews",
        main = "Rating distribution by reviewer type")
legend("topleft", c("Flagged reviewers", "Other reviewers"),
       fill = c("black", "white"), bty = "n")
box()
dev.off()

# 3. Product level (Table 2, Figure 2)
# Rating statistics use non-flagged reviews only;
# the flagged proportion uses all reviews.
share <- tapply(d$flag, d$asin, mean)
other <- split(d$rating[!d$flag], d$asin[!d$flag])
prod_other <- data.frame(
  asin    = names(other),
  n_other = sapply(other, length),
  mean    = sapply(other, mean),
  skew    = sapply(other, skewness),
  entropy = sapply(other, entropy),
  five    = sapply(other, function(x) mean(x == 5)),
  row.names = NULL
)
prod_other$flagged <- as.numeric(share[prod_other$asin])

big <- prod_other[prod_other$n_other >= 30, ]
cat("Products with at least 30 non-flagged reviews:", nrow(big), "\n")
big$group <- cut(big$flagged, breaks = c(-Inf, 0.05, 0.25, 0.50, Inf),
                 labels = c("0-5%", "5-25%", "25-50%", ">50%"))
print(table(big$group))
print(aggregate(cbind(entropy, skew, mean, five) ~ group,
                data = big, FUN = median))

for (v in c("mean", "five", "entropy", "skew")) {
  test <- cor.test(big$flagged, big[[v]], method = "spearman", exact = FALSE)
  cat(v, ": rho =", round(unname(test$estimate), 4),
      " p =", signif(test$p.value, 3), "\n")
}

png("Figure2.png", width = 3000, height = 1500, res = 300)
par(mfrow = c(1, 2), mar = c(6, 5, 4, 2))
boxplot(entropy ~ group, data = big, col = "white", las = 1,
        xlab = "Flagged Reviews (%)", ylab = "Entropy (bits)", main = "Entropy")
boxplot(skew ~ group, data = big, col = "white", las = 1,
        xlab = "Flagged Reviews (%)", ylab = "Skewness", main = "Skewness")
dev.off()

# 4. Two products with similar overall averages (Figure 3)
pair <- c(A = "B07W4H5116", B = "B07YDPJK7F")
for (k in names(pair)) {
  x <- d[d$asin == pair[k], ]
  cat("\nProduct", k, "- all reviews (flagged share",
      round(mean(x$flag), 3), ")\n")
  print(round(summ(x$rating), 3))
  cat("Product", k, "- non-flagged reviews only\n")
  print(round(summ(x$rating[!x$flag]), 3))
}
pr <- rbind(shares(d$rating[d$asin == pair["A"]]),
            shares(d$rating[d$asin == pair["B"]]))

png("Figure3.png", width = 2400, height = 1600, res = 300)
barplot(100 * pr, beside = TRUE, col = c("black", "white"),
        names.arg = 1:5, ylim = c(0, 80),
        xlab = "Star rating", ylab = "Percentage of reviews",
        main = "Two products with similar average ratings")
legend("topleft", c("Product A (mean 4.06)", "Product B (mean 4.04)"),
       fill = c("black", "white"), bty = "n")
box()
dev.off()

# 5. Sample size and uncertainty, all reviews (Figure 4)
all_r <- split(d$rating, d$asin)
prod <- data.frame(n = sapply(all_r, length), mean = sapply(all_r, mean),
                   sd = sapply(all_r, sd))
valid <- prod$n > 1
prod$ci_width <- NA_real_
prod$ci_width[valid] <- 2 * qt(0.975, prod$n[valid] - 1) *
  prod$sd[valid] / sqrt(prod$n[valid])

overall_sd <- sd(d$rating)
ci_full <- function(n) 2 * qt(0.975, n - 1) * overall_sd / sqrt(n)
cat("\nOverall SD:", round(overall_sd, 2), "\n")
for (n in c(10, 100, 2000)) cat("n =", n, "width =", round(ci_full(n), 2), "\n")
cat("Products with fewer than 30 reviews:", sum(prod$n < 30), "\n")
cat("Perfect 5.0 with 10 or fewer reviews:",
    sum(prod$n <= 10 & prod$mean == 5), "\n")
cat("Products with zero-width intervals:",
    sum(prod$ci_width == 0, na.rm = TRUE), "\n")

small <- prod[prod$n >= 5, ]
png("Figure4.png", width = 2700, height = 1600, res = 300)
plot(small$n, small$ci_width, log = "x", cex = 0.6, ylim = c(0, 5.2),
     xlab = "Number of reviews (log scale)",
     ylab = "Width of 95% confidence interval (stars)",
     main = "Uncertainty falls as the number of reviews grows")
curve(ci_full(x), from = 5, to = max(prod$n), add = TRUE, lwd = 2)
legend("topright", c("Products", "Overall rating spread"),
       pch = c(1, NA), lty = c(NA, 1), lwd = c(NA, 2), bty = "n")
dev.off()
