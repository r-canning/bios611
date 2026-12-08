library(factoextra)
library(gridExtra)
library(ggfortify)
library(plotly)
library(dplyr)
library(tidyr)
library(tibble)
library(ggplot2)
library(patchwork)

source("pgm/pca_prep.R")

scores <- as.data.frame(test$x[, 1:5])
summary(test)


p1<-ggplot(scores, aes(x = PC1, y = PC2,
                       color = sub$out_state_pct_domestic)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  scale_colour_viridis_c(option = "plasma") +
  labs(
    title = "PCA Scores by out of state pct",
    color = "out of state pct"
  )

p2<-ggplot(scores, aes(x = PC1, y = PC2,
                       color = sub$CONTROL)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  labs(
    title = "PCA Scores by Institutional Control",
    color = "Institutional Control"
  )

p3<-ggplot(scores, aes(x = PC1, y = PC2,
                       color = sub$INSTSIZE)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  labs(
    title = "PCA Scores by Institution Size",
    color = "Institution Size"
  )

p4<-ggplot(scores, aes(x = PC1, y = PC2,
                       color = sub$REGION)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  labs(
    title = "PCA Scores by Region",
    color = "Region"
  )

box<-p1 + p2 + p3 + p4 + 
  plot_layout(ncol = 2, axes = "collect", axis_titles = "collect")
box
ggsave("figures/pca1.png",box, width = 9, height = 6, units = "in")
