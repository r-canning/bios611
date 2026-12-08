library(factoextra)
library(gridExtra)
library(ggfortify)
library(plotly)
library(dplyr)
library(tidyr)
library(tibble)
library(ggplot2)
library(patchwork)

ipeds <- readRDS("data/ipeds_fin.RDS")
ipeds$ENDOWpUGDSlog <- log(ipeds$ENDOWpUGDS)
ipeds$UGDPSlog <- log(ipeds$UGDS)
ipeds$NPT4p10 <- ipeds$NPT4/10000

ipeds$ASSOC1_n <- as.numeric(ipeds$ASSOC1)
ipeds$SLOA_n <- as.numeric(ipeds$SLOA)
ipeds$SLO6_n <- as.numeric(ipeds$SLO6)


sub <-ipeds %>% 
  select(c(
    INSTNM,
    LOCALE,
    INSTSIZE,
    REGION,
    UGDPSlog,
    CONTROL,
    ADM_RATE,
    SAT_AVG,
    NPT4p10,
    ENDOWpUGDSlog,
    HOUSEpUGDS,
    STUFACR,
    ASSOC1_n,
    SLOA_n,
    SLO6_n,
    out_state_pct_domestic))

sub <- na.omit(sub)
y <- sub %>% select(out_state_pct_domestic)
x <- sub %>% select(-c(CONTROL,INSTNM,out_state_pct_domestic,LOCALE,INSTSIZE,REGION))

test <- prcomp(x, scale = TRUE)

scores <- as.data.frame(test$x[, 1:5])
summary(test)

##SCREE plot
scree<-fviz_eig(test, col.var="blue")
ggsave("figures/scree.png",scree, width = 9, height = 6, units = "in")



# ```{r, fig.height=6,fig.width=10}
p2<-ggplot(scores, aes(x = PC1, y = PC2,
                       color = sub$CONTROL)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  labs(
    title = "PCA Scores by Institutional Control",
    color = "Institutional Control"
  )


p1<-ggplot(scores, aes(x = PC1, y = PC2,
                       color = sub$out_state_pct_domestic)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  scale_colour_viridis_c(option = "plasma") +
  labs(
    title = "PCA Scores by out of state pct",
    color = "out of state pct"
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



loadings <- as.data.frame(test$rotation)

loadings$Variable <- rownames(loadings)
loadings_melted <- reshape2::melt(loadings, id.vars = "Variable", variable.name = "PrincipalComponent", value.name = "LoadingScore")

colors <- hcl.colors(15, palette = "Dynamic")

ggplot(loadings_melted,
       aes(x = PrincipalComponent,
           y = Variable,
           fill = LoadingScore)) +
  geom_tile(color = "white") +
  scale_fill_gradient2(
    low = "#A30000",
    mid = "white",
    high = "#004B95",
    midpoint = 0,
    limits = c(-1, 1)
  ) +
  labs(
    title = "PCA Variable Loadings",
    x = "Principal Component",
    y = "Variable",
    fill = "Loading"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    panel.grid = element_blank()
  )

top_loadings <- loadings_melted %>%
  filter(PrincipalComponent %in% c("PC1","PC2","PC3","PC4","PC5")) %>%
  group_by(PrincipalComponent) %>%
  slice_max(
    order_by = abs(LoadingScore),
    n = 5
  ) %>%
  ungroup()

tlplot<-ggplot(top_loadings,
       aes(x = reorder(Variable, LoadingScore),
           y = LoadingScore,
           fill = LoadingScore > 0)) +
  geom_col() +
  coord_flip() +
  facet_wrap(~PrincipalComponent, scales = "free_y", ncol = 3, nrow = 4) +
  scale_fill_manual(
    values = c("#A30000", "#004B95"),
    guide = "none"
  ) +
  theme_minimal() +
  labs(
    title = "Top Five Variable Loadings by Component (PC1-PC5)",
    x = "Variable",
    y = "Loading"
  )

s_tl<-scree/tlplot + plot_layout(heights = c(2,4))

ggsave("figures/loadings.png",s_tl, width = 9, height = 8, units = "in")


scores <- as.data.frame(test$x[, 1:5])

# Add college names from your original dataset
scores$college <- sub$INSTNM

# Colleges with the highest PC1 scores
scores %>%
  arrange(desc(PC1)) %>%
  select(college, PC1) %>%
  head(10)


# Colleges with the highest PC2 scores
scores %>%
  arrange(desc(PC2)) %>%
  select(college, PC2) %>%
  head(10)

set.seed(123)

kmeans_result <- kmeans(
  scores[, 1:5],
  centers = 4,
  nstart = 25
)
scores$cluster <- as.factor(kmeans_result$cluster)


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

# Attach cluster assignments to original data
sub_clustered <- sub %>%
  mutate(cluster = scores$cluster)

library(dplyr)
library(arsenal)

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


scores %>%
  group_by(cluster) %>%
  summarise(
    across(PC1:PC5, mean),
    .groups = "drop"
  ) %>%
  pivot_longer(
    cols = PC1:PC5,
    names_to = "PC",
    values_to = "MeanScore"
  ) %>%
  ggplot(aes(x = PC, y = cluster, fill = MeanScore)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(MeanScore, 2))) +
  scale_fill_gradient2(
    low = "#A30000",
    mid = "white",
    high = "#004B95",
    midpoint = 0
  ) +
  labs(
    title = "Principal Component Profiles by Cluster",
    x = "Principal Component",
    y = "Cluster",
    fill = "Mean PC Score"
  ) +
  theme_minimal()

