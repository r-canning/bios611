library(ggeffects)
library(dplyr)
library(ggplot2)
library(scales)
library(patchwork)


models <- readRDS("results/regression_models.rds")
list2env(models, envir = .GlobalEnv)

model1<-Baseline
model2<-Selectivity
model3<-Resources
model4<-Interaction
rm(Baseline)
rm(Selectivity)
rm(Resources)
rm(Interaction)


ipeds <- readRDS("data/ipeds_cc.RDS")


# Recover centering constants
adm_mean <- mean(ipeds$ADM_RATE, na.rm = TRUE)
sat_mean <- mean(ipeds$SAT_AVG, na.rm = TRUE)
endow_mean <- mean(ipeds$ENDOWpUGDSlog, na.rm = TRUE)

# Generate adjusted predictions
pred_adm <- predict_response(
  model4,
  terms = c("ADM_RATE_c [all]", "CONTROL"),
  margin = "empirical"
) %>%
  as.data.frame() %>%
  mutate(x = x + adm_mean)

pred_sat <- predict_response(
  model4,
  terms = c("SAT_AVG_c [all]", "CONTROL"),
  margin = "empirical"
) %>%
  as.data.frame() %>%
  mutate(x = x + sat_mean)

pred_endow <- predict_response(
  model4,
  terms = c("ENDOW_c [all]", "CONTROL"),
  margin = "empirical"
) %>%
  as.data.frame() %>%
  mutate(x = (x + endow_mean))

plot_interaction <- function(data, xlab, title) {
  
  ggplot(
    data,
    aes(x = x, y = predicted,
        color = group, fill = group)
  ) +
    geom_ribbon(
      aes(ymin = conf.low, ymax = conf.high),
      alpha = 0.15,
      color = NA
    ) +
    geom_line(linewidth = 1) +
    labs(
      x = xlab,
      y = "Predicted out-of-state enrollment (%)",
      color = "Institutional Control",
      fill = "Institutional Control",
      title = title
    ) +
    theme_minimal(base_size = 12) +
    theme(
      legend.position = "bottom",
      panel.grid.minor = element_blank(),
      plot.title = element_text(face = "bold")
    )
}

p1 <- plot_interaction(
  pred_adm,
  "Admission Rate",
  "Admission Rate"
) +
  scale_x_continuous(labels = label_percent())

p2 <- plot_interaction(
  pred_sat,
  "Average SAT Score",
  "SAT Score"
)

p3 <- plot_interaction(
  pred_endow,
  "Endowment per Undergraduate",
  "Institutional Endowment"
) +
  scale_x_continuous(transform = "log",
                     labels = label_dollar (suffix = "k")
  )

regression_plot <- (
  p1 |
    (p2 + labs(y = NULL)) |
    (p3 + labs(y = NULL))
) +
  plot_layout(guides = "collect", axes="collect_y") +
  plot_annotation(
    title = "Adjusted Associations with Out-of-State Enrollment",
    subtitle = paste(
      "Predictions from multivariable linear regression",
      "stratified by institutional control"
    ),
    caption = "Shaded regions represent 95% confidence intervals.",
    tag_levels = "A"
  ) &
  theme(legend.position = "bottom")

ggsave(
  "figures/regression.png",
  regression_plot,
  width = 12,
  height = 7,
  dpi = 300
)