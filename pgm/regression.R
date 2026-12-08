library(ggplot2)
library(dplyr)
library(tidyverse)
library(car)
library(modelsummary)
library(pROC)
library(marginaleffects)


analysis_data <- readRDS("data/ipeds_cc.RDS")

model1 <- lm(
  out_state_pct_domestic ~ 
    CONTROL +
    REGION +
    LOCALE +
    INSTSIZE,
  data = analysis_data
)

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

models <- list(
  "Baseline" = model1,
  "Selectivity" = model2,
  "Resources" = model3,
  "Interaction" = model4
)

saveRDS(models, "results/regression_models.rds")



