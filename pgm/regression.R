library(ggplot2)
library(dplyr)
library(tidyverse)
library(car)
library(modelsummary)
library(pROC)
library(marginaleffects)


ipeds <- readRDS("data/ipeds_fin.RDS")

ipeds_pcip <- ipeds %>% select(starts_with("PCIP_"))
ipeds_cip <- ipeds %>% select(starts_with("CIP_"))
covariates<-c("CONTROL",names(ipeds_pcip)[-8],"ADM_RATE", "SAT_AVG", "tuition_diff", "STUFACR",
              "ENDOWpUGDS", "HOUSEpUGDS", "RET_PCF", "NPT4","INSTSIZE",
              "SLO6", "ASSOC1", "LOCALE", "SLOA", names(ipeds_cip))

formula <- reformulate(covariates, response = "out_state_pct_domestic")

ipeds$ENDOWpUGDSp10 <- ipeds$ENDOWpUGDS/10000
ipeds$NPT4p10 <- ipeds$NPT4/10000

ipeds$ENDOWpUGDSlog <- log(ipeds$ENDOWpUGDS)


ipeds <- ipeds |>
  mutate(
    ADM_RATE_c = ADM_RATE - mean(ADM_RATE, na.rm = TRUE),
    SAT_AVG_c = SAT_AVG - mean(SAT_AVG, na.rm = TRUE),
    ENDOW_c = ENDOWpUGDSlog -
      mean(ENDOWpUGDSlog, na.rm = TRUE)
  )

analysis_data <- ipeds |>
  filter(
    complete.cases(
      out_state_pct_domestic,
      CONTROL,
      REGION,
      LOCALE,
      INSTSIZE,
      ADM_RATE,
      SAT_AVG,
      ENDOWpUGDSlog,
      HOUSEpUGDS,
      ASSOC1,
      SLO6,
      SLOA,
      STUFACR
    )
  )


model1 <- lm(
  out_state_pct_domestic ~ 
    CONTROL +
    REGION +
    LOCALE +
    INSTSIZE,
  data = analysis_data
)

# Both models tell a similar story here.
# 
# Compared with institutions with fewer than 1,000 students:
#   - Institutions with 10,000–19,999 students have significantly higher out-of-state enrollment.
# - Institutions with 20,000 or more students have significantly higher out-of-state enrollment.
# - The smaller size categories don't show statistically significant differences.

model2 <- lm(
  out_state_pct_domestic ~ 
    CONTROL +
    REGION +
    LOCALE +
    INSTSIZE +
    ADM_RATE +
    SAT_AVG,
  data = analysis_data
)

model3 <- lm(
  out_state_pct_domestic ~ 
    CONTROL +
    REGION +
    LOCALE +
    INSTSIZE +
    ADM_RATE +
    SAT_AVG +
    ENDOWpUGDSlog +
    HOUSEpUGDS+
    ASSOC1+
    SLO6+
    SLOA+
    STUFACR,
  data = analysis_data
)

model4 <- lm(
  out_state_pct_domestic ~ 
    CONTROL * (ADM_RATE_c + SAT_AVG_c  + ENDOW_c)+
    REGION +
    LOCALE +
    INSTSIZE +
    ASSOC1 +
    HOUSEpUGDS+
    SLO6+
    SLOA+
    STUFACR,
  data = analysis_data
)

modelsummary(
  list(
    "Baseline" = model1,
    "Selectivity" = model2,
    "Resources" = model3,
    "Interaction" = model4
  ),
  stars = c("*"=0.05),
  output = "html"
)

models <- list(
  "Baseline" = model1,
  "Selectivity" = model2,
  "Resources" = model3,
  "Interaction" = model4
)

saveRDS(models, "results/regression_models.rds")

library(broom)

models <- list(
  "Baseline" = model1,
  "Selectivity" = model2,
  "Resources" = model3,
  "Interactions" = model4
)

model_fit <- imap_dfr(
  models,
  ~ glance(.x) %>% mutate(Model = .y)
) %>%
  select(
    Model,
    nobs,
    r.squared,
    adj.r.squared,
    sigma,
    AIC
  ) %>%
  mutate(
    Delta_R2 = r.squared - lag(r.squared)
  )

knitr::kable(model_fit, digits = 3)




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

regression_plot

ggsave(
  "figures/regression.png",
  regression_plot,
  width = 12,
  height = 7,
  dpi = 300
)

