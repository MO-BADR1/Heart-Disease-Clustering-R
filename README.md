# Heart Disease Unsupervised Clustering Analysis (R)

An end-to-end unsupervised machine learning project in **R** analyzing the Heart Disease dataset (`Heartdiseas.txt`) to uncover clinically meaningful patient risk profiles without relying on target labels. The project compares four clustering paradigms—**K-Means**, **Fuzzy C-Means (FCM)**, **Gaussian Mixture Models (GMM)**, and **DBSCAN**—alongside feature engineering and feature subset impact analysis.

---

## Dataset & Preprocessing

* **Raw Dataset:** 306 observations and 12 variables (`Heartdiseas.txt`).
* **Data Cleaning:**
  * Removed **3 duplicate records**, resulting in **303 unique patients**.
  * Imputed missing values in `slope` using the mode (`1`).
  * Dropped the non-informative identifier column (`id`).
  * **Outlier Retention:** Extreme clinical values (e.g., high cholesterol and ST depression) were retained as medically valid high-risk cases rather than noise.
* **Feature Engineering:** Created **`hr_ratio`** (`thalach / (220 - age)`), capturing the percentage of age-predicted maximum heart rate achieved during exercise.
* **Standardization:** Applied Z-score standardization (`scale()`) across all 12 features prior to distance-based modeling.

---

## Optimal Cluster Selection (`k = 2`)

Both the **Elbow Method** (Total Within-Cluster Sum of Squares dropping sharply from `3624` at `k = 1` to `2933` at `k = 2`) and the **Average Silhouette Method** (peaking at **`0.1859`** for `k = 2`) independently confirmed two clusters as the optimal partition.

![Elbow and Silhouette Methods](Plots/2_Analysis_and_Models/05_elbow_silhouette.png)

---

## Models Comparison

Four clustering algorithms were evaluated on the full 12 standardized features using the **Average Silhouette Score**:

| Model | Key Parameters | Avg. Silhouette Score | Notes |
| :--- | :--- | :---: | :--- |
| **K-Means** | `centers = 2`, `nstart = 25` | **0.1859** | Best overall separation and stability |
| **Fuzzy C-Means** | `centers = 2`, `m = 2` | **0.1817** | Soft clustering closely aligned with K-Means |
| **DBSCAN** | `eps = 3.0`, `minPts = 5` | **0.1536** | Evaluated excluding noise points (`cluster == 0`) |
| **GMM** | `G = 2` | **0.1301** | 75.6% agreement (229/303) with K-Means |

> **DBSCAN Parameter Selection:** `eps = 3.0` was selected from the knee of the 5-NN distance plot (`Plots/2_Analysis_and_Models/06_knn_distplot.png`).

![Clustering Models Comparison](Plots/2_Analysis_and_Models/08_models_comparison.png)

![Four Models Cluster Visualization](Plots/2_Analysis_and_Models/07_four_models_clusters.png)

---

## Feature Impact Analysis

To evaluate the impact of feature engineering and dimensionality on clustering quality, K-Means (`k = 2`) was re-evaluated across four feature subsets:

| Feature Set | Features Included | Avg. Silhouette Score |
| :--- | :--- | :---: |
| **Original 11 (No `hr_ratio`)** | All cleaned features without `hr_ratio` | `0.1710` |
| **All 12 Features** | Full standardized dataset including `hr_ratio` | `0.1859` |
| **Continuous Only (5)** | `age`, `trestbps`, `chol`, `thalach`, `oldpeak` | `0.2359` |
| **Key Cardiac Stress (5)** | `cp`, `thalach`, `exang`, `oldpeak`, `slope` | **0.3365** |

* Adding `hr_ratio` improved the full-feature Silhouette score from `0.1710` to `0.1859`.
* Focusing on the five primary cardiac stress indicators nearly doubled cluster separation (**`0.3365`**), reducing noise from weakly differentiating variables such as serum cholesterol.

---

## Clinical Interpretation of Clusters (K-Means)

Mean feature values on the unscaled dataset (`heart_clean`) reveal two distinct clinical profiles:

| Metric | Cluster 1 — Higher Risk (`n = 125`) | Cluster 2 — Lower Risk (`n = 178`) |
| :--- | :---: | :---: |
| **Mean Age** | `57.5` years | `52.3` years |
| **Max Heart Rate (`thalach`)** | `129.8` bpm | `163.5` bpm |
| **Heart Rate Ratio (`hr_ratio`)** | `80.0%` | `97.6%` |
| **Exercise-Induced Angina (`exang`)** | `64.8%` | `10.1%` |
| **ST Depression (`oldpeak`)** | `1.79` | `0.51` |
| **Resting Blood Pressure (`trestbps`)** | `134.8` mmHg | `129.5` mmHg |
| **Cholesterol (`chol`)** | `245.1` mg/dl | `247.8` mg/dl |

---

## Project Structure

```text
Heart-Disease-Clustering-R/
├── heart_v2.R                          # Full R script (preprocessing, modeling, evaluation, plotting)
├── Heartdiseas.txt                     # Dataset
├── README.md                           # Project documentation
└── Plots/
    ├── 1_Before_Cleaning/
    │   ├── 01_histograms.png
    │   └── 02_boxplots.png
    └── 2_Analysis_and_Models/
        ├── 03_age_vs_thalach.png
        ├── 04_pairwise_plots.png
        ├── 05_elbow_silhouette.png
        ├── 06_knn_distplot.png
        ├── 07_four_models_clusters.png
        └── 08_models_comparison.png