rm(list = ls())
setwd("D:/Project_SI_V2")
getwd()

library(cluster)
library(e1071)
library(mclust)
library(dbscan)

heart_data <- read.csv("Heartdiseas.txt", na.strings = "")
dim(heart_data)
names(heart_data)
head(heart_data)
str(heart_data)
summary(heart_data)
sum(is.na(heart_data))
sum(duplicated(heart_data))

heart_clean <- heart_data
heart_clean <- heart_clean[!duplicated(heart_clean), ]
table(heart_clean$slope)
heart_clean$slope[is.na(heart_clean$slope)] <- 1
heart_clean$id <- NULL

heart_clean$hr_ratio <- heart_clean$thalach / (220 - heart_clean$age)
heart_scaled <- as.data.frame(scale(heart_clean))
summary(heart_scaled)

cor(heart_clean$age, heart_clean$thalach)
cor(heart_clean$age, heart_clean$trestbps)
cor(heart_clean$age, heart_clean$chol)
cor(heart_clean$thalach, heart_clean$oldpeak)
cor(heart_clean$thalach, heart_clean$hr_ratio)

dist_matrix <- dist(heart_scaled)

set.seed(123)
wss <- c()
for (k in 1:10) {
  km <- kmeans(heart_scaled, centers = k, nstart = 25)
  wss[k] <- km$tot.withinss
}
data.frame(k = 1:10, WSS = wss)

set.seed(123)
sil_scores <- c()
for (k in 2:10) {
  km <- kmeans(heart_scaled, centers = k, nstart = 25)
  sil <- silhouette(km$cluster, dist_matrix)
  sil_scores[k - 1] <- mean(sil[, 3])
}
data.frame(k = 2:10, Avg_Silhouette = sil_scores)

set.seed(123)
km_model <- kmeans(heart_scaled, centers = 2, nstart = 25)
table(km_model$cluster)

set.seed(123)
fcm_model <- cmeans(as.matrix(heart_scaled), centers = 2, m = 2)
table(fcm_model$cluster)
head(fcm_model$membership)

set.seed(123)
gmm_model <- Mclust(heart_scaled, G = 2)
table(gmm_model$classification)
head(gmm_model$z)

db_model <- dbscan(heart_scaled, eps = 3.0, minPts = 5)
table(db_model$cluster)

sil_km <- silhouette(km_model$cluster, dist_matrix)
avg_sil_km <- mean(sil_km[, 3])

sil_fcm <- silhouette(fcm_model$cluster, dist_matrix)
avg_sil_fcm <- mean(sil_fcm[, 3])

sil_gmm <- silhouette(gmm_model$classification, dist_matrix)
avg_sil_gmm <- mean(sil_gmm[, 3])

db_valid <- db_model$cluster > 0
sil_db <- silhouette(db_model$cluster[db_valid], dist(heart_scaled[db_valid, ]))
avg_sil_db <- mean(sil_db[, 3])

model_comparison <- data.frame(
  Model = c("K-Means", "Fuzzy C-Means", "GMM", "DBSCAN (No Noise)"),
  Avg_Silhouette = c(avg_sil_km, avg_sil_fcm, avg_sil_gmm, avg_sil_db)
)
model_comparison

table(km_model$cluster, gmm_model$classification)

set.seed(123)
km_no_hr <- kmeans(heart_scaled[, -12], centers = 2, nstart = 25)
sil_no_hr <- mean(silhouette(km_no_hr$cluster, dist(heart_scaled[, -12]))[, 3])

cont_cols <- c("age", "trestbps", "chol", "thalach", "oldpeak")
set.seed(123)
km_cont <- kmeans(heart_scaled[, cont_cols], centers = 2, nstart = 25)
sil_cont <- mean(silhouette(km_cont$cluster, dist(heart_scaled[, cont_cols]))[, 3])

key_cols <- c("cp", "thalach", "exang", "oldpeak", "slope")
set.seed(123)
km_key <- kmeans(heart_scaled[, key_cols], centers = 2, nstart = 25)
sil_key <- mean(silhouette(km_key$cluster, dist(heart_scaled[, key_cols]))[, 3])

feature_impact <- data.frame(
  Feature_Set = c("All 12 Features", "Original 11 (No hr_ratio)", "Continuous Only (5)", "Key Cardiac Stress (5)"),
  Avg_Silhouette = c(avg_sil_km, sil_no_hr, sil_cont, sil_key)
)
feature_impact

aggregate(heart_clean, by = list(Cluster = km_model$cluster), FUN = mean)

dir.create("Plots", showWarnings = FALSE)
dir.create("Plots/1_Before_Cleaning", showWarnings = FALSE)
dir.create("Plots/2_Analysis_and_Models", showWarnings = FALSE)

png("Plots/1_Before_Cleaning/01_histograms.png", width = 1000, height = 700)
par(mfrow = c(2, 2))
hist(heart_data$age, col = "lightblue", main = "Age", xlab = "Age")
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
hist(heart_data$trestbps, col = "lightgreen", main = "Resting Blood Pressure", xlab = "trestbps")
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
hist(heart_data$chol, col = "lightcoral", main = "Cholesterol", xlab = "chol")
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
hist(heart_data$thalach, col = "khaki", main = "Max Heart Rate", xlab = "thalach")
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
dev.off()

png("Plots/1_Before_Cleaning/02_boxplots.png", width = 1000, height = 700)
par(mfrow = c(2, 2))
boxplot(heart_data$trestbps, col = "lightgreen", main = "Blood Pressure", ylab = "trestbps")
rug(heart_data$trestbps, side = 2)
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
boxplot(heart_data$chol, col = "lightcoral", main = "Cholesterol", ylab = "chol")
rug(heart_data$chol, side = 2)
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
boxplot(heart_data$thalach, col = "khaki", main = "Max Heart Rate", ylab = "thalach")
rug(heart_data$thalach, side = 2)
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
boxplot(heart_data$oldpeak, col = "plum", main = "ST Depression (oldpeak)", ylab = "oldpeak")
rug(heart_data$oldpeak, side = 2)
mtext("Before Cleaning (Raw Data)", side = 3, line = 0.2, col = "red")
dev.off()

png("Plots/2_Analysis_and_Models/03_age_vs_thalach.png", width = 900, height = 650)
plot(heart_clean$age, heart_clean$thalach, col = "blue", pch = 19,
     main = "Age vs Max Heart Rate", xlab = "Age", ylab = "Max Heart Rate")
mtext("After Cleaning", side = 3, line = 0.2, col = "darkgreen")
dev.off()

png("Plots/2_Analysis_and_Models/04_pairwise_plots.png", width = 1000, height = 800)
plot(heart_clean[, c("age", "trestbps", "chol", "thalach", "oldpeak")],
     main = "Pairwise Relationships (After Cleaning)")
dev.off()

png("Plots/2_Analysis_and_Models/05_elbow_silhouette.png", width = 1100, height = 550)
par(mfrow = c(1, 2))
plot(1:10, wss, type = "b", col = "blue", pch = 19,
     xlab = "Number of Clusters (k)", ylab = "Total Within-Cluster SS", main = "Elbow Method")
plot(2:10, sil_scores, type = "b", col = "red", pch = 19,
     xlab = "Number of Clusters (k)", ylab = "Average Silhouette Score", main = "Silhouette Method")
dev.off()

png("Plots/2_Analysis_and_Models/06_knn_distplot.png", width = 900, height = 600)
kNNdistplot(heart_scaled, k = 5)
abline(h = 3.0, col = "red", lty = 2)
dev.off()

png("Plots/2_Analysis_and_Models/07_four_models_clusters.png", width = 1100, height = 800)
par(mfrow = c(2, 2))
plot(heart_clean$age, heart_clean$thalach, col = km_model$cluster, pch = 19,
     main = "K-Means", xlab = "Age", ylab = "Max Heart Rate")
plot(heart_clean$age, heart_clean$thalach, col = fcm_model$cluster, pch = 19,
     main = "Fuzzy C-Means", xlab = "Age", ylab = "Max Heart Rate")
plot(heart_clean$age, heart_clean$thalach, col = gmm_model$classification, pch = 19,
     main = "GMM", xlab = "Age", ylab = "Max Heart Rate")
plot(heart_clean$age, heart_clean$thalach, col = db_model$cluster + 1, pch = 19,
     main = "DBSCAN (Black = Outliers)", xlab = "Age", ylab = "Max Heart Rate")
dev.off()

png("Plots/2_Analysis_and_Models/08_models_comparison.png", width = 950, height = 600)
barplot(model_comparison$Avg_Silhouette,
        names.arg = model_comparison$Model,
        col = c("steelblue", "orange", "forestgreen", "tomato"),
        main = "Clustering Models Comparison (Silhouette Score)",
        ylab = "Average Silhouette Score")
dev.off()