library(dplyr)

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