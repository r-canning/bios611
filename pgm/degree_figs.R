library(ggplot2)
library(dplyr)
library(tidyverse)
library(patchwork)
library(scales)

ipeds <- readRDS("~/work/data/ipeds_fin.RDS")


ipeds %>%
  subset(!is.na(out_group)&!is.na(PCIP11)&PCIP11<.5) %>%
  ggplot(aes(x=out_group, y = PCIP11))+
  geom_boxplot()

ipeds_pcip<-ipeds %>%
  select(starts_with("PCIP_")) %>%
  mutate (all = rowSums(across()))

cor(ipeds_pcip, use = "pairwise.complete.obs")

degreelabs <- dict_sub%>%
  filter(grepl("PCIP", `VARIABLE NAME`))%>%
  select(c(`VARIABLE NAME`,LABEL))

degrees <- ipeds %>%
  subset(!is.na(out_group))%>%
  select(c(UnitID,out_group,INSTNM,CITY,STABBR,ADM_RATE,CONTROL, total,out_state_pct,starts_with("PCIP_"),))%>%
  pivot_longer(
    cols = starts_with("PCIP"),
    names_to = "Category",
    values_to = "Proportion"
  )

degrees_sum <- degrees %>%
  group_by(out_group, Category) %>%
  summarise(
    mean_proportion = mean(Proportion, na.rm = TRUE),
    .groups = "drop"
  )

degrees_sum <- merge(degrees_sum, degreelabs, by.x = "Category", by.y="VARIABLE NAME",all.x = TRUE)

ipeds_pcip <- ipeds %>% select(starts_with("PCIP_"))
cor_matrix <- cor(ipeds_pcip, method = "pearson", use = "complete.obs")
p.mat <- rcorr(as.matrix(ipeds_pcip))$P 
diag(p.mat) <- 0 

round(cor_matrix, 2)

corrplot(
  cor_matrix, p.mat = p.mat, sig.level = 0.05, insig = "blank",
  diag = FALSE, type = "upper", order = "hclust",
  tl.col = "black", tl.srt = 45,
  col = colorRampPalette(c("#b2182b", "white", "#3a86d4"))(200)
)

degrees %>%
  group_by(Category, CONTROL) %>%
  summarise(
    avg_proportion = mean(Proportion, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  ggplot(aes(x=Category, y=avg_proportion, fill = CONTROL))+
  geom_col(position="dodge")+
  coord_flip()

ggplot(degrees,
       aes(x = Proportion,
           y = out_state_pct,
           color = CONTROL)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", se = TRUE) +
  facet_wrap(~ Category) +
  labs(
    x = "Proportion of Degrees",
    y = "Out-of-State Enrollment (%)",
    color = "Control"
  ) +
  theme_minimal()

ggplot(degrees,
       aes(x = Proportion,
           y = out_state_pct)) +
  geom_point(alpha = 0.35) +
  geom_smooth(method = "loess", se = TRUE) +
  facet_grid(CONTROL ~ Category) +
  labs(
    x = "Proportion of Degrees",
    y = "Out-of-State Enrollment (%)"
  ) +
  theme_minimal()

loess<-ggplot(degrees,
       aes(x = Proportion,
           y = out_state_pct,
           color = CONTROL)) +
  geom_point(alpha = 0.35) +
  geom_smooth(method = "loess", se = TRUE) +
  facet_wrap(~Category, scales = "free_x") +
  labs(
    x = "Proportion of Degrees",
    y = "Out-of-State Enrollment (%)",
    color = "Control"
  ) +
  theme_minimal()

ggsave("figures/loess.png",loess, width = 9, height = 6, units = "in")


heatmap<-ggplot(degrees_sum,
       aes(y = Category,
           x = out_group,
           fill = mean_proportion)) +
  geom_tile(color = "white") +
  scale_fill_viridis_c(
    name = "Mean Proportion"
  ) +
  labs(
    x = "Out-of-State Enrollment",
    y = "Proportion of degrees offered"
  ) +
  # scale_y_discrete(labels = scales::label_wrap(50))+
  theme_minimal()+
  theme(
    axis.text.y = element_text(vjust = 1)
  )
ggsave("figures/heatmap.png",heatmap, width = 9, height = 5, units = "in")
