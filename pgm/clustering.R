library(dplyr)
library(arsenal)
library(ggplot2)
library(patchwork)
library(plotly)

source("pgm/pca_prep.R")

scores <- as.data.frame(test$x[, 1:5])

# Add college names from your original dataset
scores$college <- sub$INSTNM

set.seed(123)

kmeans_result <- kmeans(
  scores[, 1:5],
  centers = 4,
  nstart = 25
)
scores$cluster <- as.factor(kmeans_result$cluster)

# Attach cluster assignments to original data
sub_clustered <- sub %>%
  mutate(cluster = scores$cluster)

cluster_data <- sub_clustered %>%
  mutate(
    enrollment = exp(UGDPSlog),
    endowment = exp(ENDOWpUGDSlog),
    net_price = NPT4p10 * 10000
  )

labels(cluster_data)  <- c(enrollment = 'Undergraduates Enrolled',
                           SAT_AVG = "Average SAT Score",
                           ADM_RATE = "Admission Rate",
                           net_price = "Average Net Price",
                           endowment = "Endowment per Student",
                           HOUSEpUGDS = "Housing Capacity per Student",
                           STUFACR = "Student Facutly Ratio",
                           out_state_pct_domestic = "Out-of-State Domestic Enrollment")

cluster_profiles <- tableby(
  cluster ~ out_state_pct_domestic +
    enrollment +
    SAT_AVG +
    ADM_RATE +
    net_price +
    endowment +
    HOUSEpUGDS +
    STUFACR,
  data = cluster_data,
  test = FALSE,
  digits = 2,
  control = tableby.control(
    numeric.stats = c("medianq1q3"),
    total = TRUE
  )
)

cluster_profile_sum<-summary(
  cluster_profiles,
  title = "Institutional Characteristics by Cluster",
  width = 50, min.split = 10
)

saveRDS(cluster_profile_sum, "results/cluster_profiles_summary.rds")

box1<-ggplot(sub_clustered,
             aes(x = cluster,
                 y = out_state_pct_domestic)) +
  geom_boxplot(alpha = 0.8) +
  labs(
    title = "Out-of-State Enrollment by Institution Cluster",
    x = "Institution Cluster",
    y = "Out-of-State Enrollment (%)"
  ) +
  theme(legend.position = "none")

box2<-ggplot(sub_clustered,
             aes(x = cluster,
                 y = out_state_pct_domestic,
                 fill = CONTROL)) +
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  labs(
    title = "Out-of-State Enrollment by Institution Cluster",
    x = "Institution Cluster",
    y = "Out-of-State Enrollment (%)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")
cluster_box<-box1+box2

ggsave("figures/cluster_box.png",cluster_box, width = 9, height = 6, units = "in")

# Create plotting data
cluster_plot_data <- cluster_data %>%
  mutate(
    PC1 = scores[, 1],
    PC2 = scores[, 2],
    Cluster = factor(kmeans_result$cluster)
  )

# Create interactive plot
cluster_plot <- ggplot(
  cluster_plot_data,
  aes(
    x = PC1,
    y = PC2,
    color = Cluster,
    text = paste0(
      "<b>Institution:</b> ", INSTNM, "<br>",
      "<b>Cluster:</b> ", Cluster, "<br>",
      "<b>Enrollment:</b> ", round(enrollment,1), "<br>",
      "<b>Acceptance Rate:</b> ", round(ADM_RATE,2), "<br>",
      "<b>Net Price:</b> $", sprintf("%.1fk", net_price / 1000), "<br>",
      "<b>Endowment per Student:</b> ", sprintf("$%.1fk",round(endowment/ 1000,2)), "<br>",
      "<b>Control:</b> ",CONTROL
    )
  )
) +
  geom_point(size = 3, alpha = 0.8) +
  stat_ellipse(type = "norm") +
  theme_minimal() +
  labs(
    title = "College Clusters Based on PCA Scores",
    x = "Principal Component 1",
    y = "Principal Component 2",
    color = "Cluster"
  )

# Convert to interactive Plotly
interactive_cluster <- ggplotly(
  cluster_plot,
  tooltip = "text"
)

interactive_cluster

htmlwidgets::saveWidget(
  interactive_cluster,
  file = "figures/interactive_cluster.html"
)
