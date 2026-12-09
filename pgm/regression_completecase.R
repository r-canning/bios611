library(dplyr)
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

saveRDS(analysis_data, "data/ipeds_cc.RDS")