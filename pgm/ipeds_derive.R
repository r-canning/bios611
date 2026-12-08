library(dplyr)

ipeds <- readRDS("data/ipeds_state_na_rm.RDS")


ipeds <- ipeds %>%
  filter(REGION != 0) %>%
  mutate(
    out_state_pct_domestic =
      RMOUSTTN / (RMOUSTTN + RMINSTTN) * 100,
    tuition_diff = TUITIONFEE_OUT - TUITIONFEE_IN,
    COST_ON_DIFF = COTSON - CINSON,
    COST_OFF_DIFF = COTSOFF - CINSOFF,
    NPT4 = coalesce(NPT4_PUB,NPT4_PRIV),
    HOUSEpUGDS = ROOMCAP/UGDS,
    ENDOWpUGDS = ENDOWBEGIN/UGDS,
    udgs_degrees_prop = degrees_bach_all/degrees_total_all,
    has_tuition_premium = case_when(
      is.na(tuition_diff) ~ NA_real_,
      tuition_diff > 0 ~ 1,
      TRUE ~ 0
    ),
    
    tuition_premium = if_else(
      is.na(tuition_diff),
      NA_real_,
      pmax(tuition_diff, 0)
    )
  )

# ipeds <- ipeds %>%
#   mutate(
#     PCIP_AGRI = rowSums(pick(PCIP01, PCIP03)),
#     PCIP_ARCH = PCIP04,
#     PCIP_ARTS = rowSums(
#       pick(PCIP05, PCIP16, PCIP23, PCIP38,
#            PCIP39, PCIP50, PCIP54)),
#     PCIP_COMM = rowSums(pick(PCIP09, PCIP10)),
#     PCIP_COMP = PCIP11,
#     PCIP_EDUC = PCIP13,
#     PCIP_ENGR = rowSums(pick(PCIP14, PCIP15)),
#     PCIP_HEALTH = PCIP51,
#     PCIP_BIOL = rowSums(pick(PCIP26, PCIP41)),
#     PCIP_PHYS = rowSums(pick(PCIP27, PCIP40)),
#     PCIP_BUS = PCIP52,
#     PCIP_SOC = rowSums(pick(PCIP42, PCIP45)),
#     PCIP_LAW = rowSums(pick(PCIP22, PCIP43, PCIP44)),
#     PCIP_APPL = rowSums(
#       pick(PCIP12, PCIP19, PCIP29, PCIP31,
#            PCIP46, PCIP47, PCIP48, PCIP49)),
#     PCIP_GENERAL = rowSums(pick(PCIP24, PCIP25, PCIP30))
#   )


ipeds <- ipeds %>%
  mutate(
    PCIP_STEM = rowSums(pick(PCIP11, PCIP14, PCIP15, PCIP26, PCIP27, PCIP40, PCIP41)),
    PCIP_HEALTH = PCIP51,
    PCIP_BUSINESS = PCIP52,
    PCIP_EDUC = PCIP13,
    PCIP_SOCSCI = rowSums(pick(PCIP42, PCIP43, PCIP44, PCIP45)),
    PCIP_HUMAN = rowSums(pick(PCIP05, PCIP16, PCIP23, PCIP24,PCIP25, PCIP38, PCIP39, PCIP54)),
    PCIP_ARTS = rowSums(pick(PCIP09, PCIP10, PCIP50)),
    PCIP_APPLIED = rowSums(
      pick(PCIP01, PCIP03, PCIP04, PCIP12,
           PCIP19, PCIP22, PCIP29, PCIP31,
           PCIP46, PCIP47, PCIP48, PCIP49)),
    
    CIP_STEM = factor(as.integer(rowSums(pick(CIP11BACHL, CIP14BACHL, CIP15BACHL,
                                       CIP26BACHL, CIP27BACHL, CIP40BACHL, CIP41BACHL))>0), labels = c("No","Yes")),
    CIP_HEALTH = factor(as.integer(CIP51BACHL > 0), labels = c("No","Yes")),
    CIP_BUSINESS = factor(as.integer(CIP52BACHL > 0), labels = c("No","Yes")),
    CIP_EDUC = factor(as.integer(CIP13BACHL > 0), labels = c("No","Yes")),
    CIP_SOCSCI = factor(as.integer(rowSums(pick(CIP42BACHL, CIP43BACHL,CIP44BACHL, CIP45BACHL))>0), labels = c("No","Yes")),
    CIP_HUMAN = factor(as.integer(rowSums(pick(CIP05BACHL, CIP16BACHL, CIP23BACHL,
                                        CIP24BACHL, CIP25BACHL, CIP38BACHL,
                                        CIP39BACHL, CIP54BACHL))>0), labels = c("No","Yes")),
    CIP_ARTS = factor(as.integer(rowSums(pick(CIP09BACHL, CIP10BACHL, CIP50BACHL))>0), labels = c("No","Yes")),
    CIP_APPLIED = factor(as.integer(rowSums(pick(CIP01BACHL, CIP03BACHL, CIP04BACHL, CIP12BACHL,
                                          CIP19BACHL, CIP22BACHL, CIP29BACHL, CIP31BACHL,
                                          CIP46BACHL, CIP47BACHL, CIP48BACHL, CIP49BACHL))>0, labels = c("No","Yes")))
  )
ipeds <- ipeds %>%
  mutate(
    INSTSIZE = factor(INSTSIZE, labels = c("Under 1,000","1,000 -4,999","5,000 -9,999",
                                                "10,000 -19,999","20,000 and above")),
    REGION = factor(REGION, labels = c("New England","Mid-East","Great Lakes","Plains","Southeast","Southwest",
                                       "Rocky Mountains","Far West")),
    CONTROL = factor(CONTROL,labels = c("Public","Private")), 
    SLO6 = factor(SLO6, labels = c("No","Yes")),
    ASSOC1 = factor(ASSOC1, labels = c("No","Yes")),
    LOCALE = factor(substr(ipeds$LOCALE,0,1), labels = c("City","Suburb","Town","Rural")),
    SLOA = factor(SLOA, levels = c(0,1),labels = c("No","Yes")),
    has_tuition_premium = factor(has_tuition_premium, labels = c("No","Yes")))



summary(ipeds$out_state_pct_domestic)
hist(ipeds$out_state_pct_domestic)


ipeds$out_group <- with(ipeds,ifelse(out_state_pct_domestic <= 5, 0,
                                     ifelse(out_state_pct_domestic <= 28,1,
                                            ifelse(out_state_pct_domestic <= 47.74,2,3))))
ipeds$out_group <- factor(ipeds$out_group, labels = c("0-5%","5-28%","28-48%","48%+"))

table(ipeds$out_group, useNA = "always")


cip_cols <- grep("^degrees_total_cip",names(ipeds),value = TRUE)

ipeds$num_fields <- rowSums(ipeds[cip_cols] > 0,na.rm = TRUE)

saveRDS(ipeds, "data/ipeds_fin.RDS")
