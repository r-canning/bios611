library(factoextra)
library(ggplot2)
library(dplyr)
library(patchwork)

source("pgm/pca_prep.R")

##SCREE plot
scree<-fviz_eig(test, col.var="blue")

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