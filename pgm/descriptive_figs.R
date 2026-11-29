library(ggplot2)
library(dplyr)
library(tidyverse)
library(patchwork)
library(scales)

ipeds <- readRDS("~/work/data/ipeds_fin.RDS")


par(mfrow = c(2, 4))
plot(ipeds$out_state_pct_domestic, ipeds$ADM_RATE, col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, ipeds$SAT_AVG, col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, ipeds$tuition_diff, col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, ipeds$STUFACR, col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, log(ipeds$ENDOWpUGDS), col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, ipeds$HOUSEpUGDS, col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, ipeds$RET_PCF, col = factor(ipeds$CONTROL))
plot(ipeds$out_state_pct_domestic, ipeds$NPT4, col = factor(ipeds$CONTROL))
par(mfrow = c(1, 1))


library(tidyverse)

plot<-ipeds %>%
  select(out_state_pct_domestic, CONTROL, ADM_RATE, SAT_AVG,
         tuition_diff, STUFACR, ENDOWpUGDS, HOUSEpUGDS,
         RET_PCF, NPT4) %>%
  pivot_longer(
    cols = c(ADM_RATE, SAT_AVG, tuition_diff, STUFACR,
             ENDOWpUGDS, HOUSEpUGDS, RET_PCF, NPT4),
    names_to = "variable",
    values_to = "value"
  ) %>%
  mutate(
    value = if_else(variable == "ENDOWpUGDS",
                    log(value), value),
    CONTROL = factor(CONTROL, labels = c("Public","Private"))
  ) %>%
  ggplot(aes(x = out_state_pct_domestic,
             y = value,
             color = CONTROL)) +
  geom_point(alpha = 0.5) +
  facet_wrap(~variable, scales = "free_y", ncol = 4,
             labeller = as_labeller(c(
               ADM_RATE = "Admission Rate",
               SAT_AVG = "Average SAT Score",
               tuition_diff = "Tuition Difference (Out-In State)",
               STUFACR = "Student-Faculty Ratio",
               ENDOWpUGDS = "Endowment per Student (Log)",
               HOUSEpUGDS = "Housing Capacity per Student",
               RET_PCF = "Retention Rate",
               NPT4 = "Average Net Price"
             ))) +
  labs(
    x = "Out-of-State Domestic Enrollment (%)",
    y = NULL,
    color = "Institution Control"
  ) +
  theme_minimal() +
  theme(
    strip.text = element_text(face = "bold"),
    legend.position = "bottom"
  )
ggsave("work/figures/plot1.png",plot)


p1<-ipeds %>%
  subset(!is.na(INSTSIZE)&!is.na(out_state_pct_domestic)) %>%
  mutate(INSTSIZE = factor(INSTSIZE, labels = c("Under 1,000","1,000 -4,999","5,000 -9,999",
                                                "10,000 -19,999","20,000 and above"))) %>%
  ggplot(aes(x=INSTSIZE, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(10))+
  xlab("Institution Size") 
p2<-ipeds %>%
  subset(!is.na(SLO6)&!is.na(out_state_pct_domestic)) %>%
  mutate(SLO6 = factor(SLO6, labels = c("No","Yes"))) %>%
  ggplot(aes(x=SLO6, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("Study Abroad Offered")
p3<-ipeds %>%
  subset(!is.na(ASSOC1)&!is.na(out_state_pct_domestic)) %>%
  mutate(ASSOC1 = factor(ASSOC1, labels = c("No","Yes"))) %>%
  ggplot(aes(x=ASSOC1, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("NCAA affiliation")
p4<-ipeds %>%
  subset(!is.na(CONTROL)&!is.na(out_state_pct_domestic)) %>%
  mutate(CONTROL = factor(CONTROL, labels = c("Public","Private"))) %>%
  ggplot(aes(x=CONTROL, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("Institution Control")
p5<-ipeds %>%
  subset(!is.na(LOCALE)&!is.na(out_state_pct_domestic)) %>%
  mutate(LOCALE = factor(substr(ipeds$LOCALE,0,1), labels = c("City","Suburb","Town","Rural"))) %>%
  ggplot(aes(x=LOCALE, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("Location")
p6<-ipeds %>%
  subset(!is.na(SLOA)&!is.na(out_state_pct_domestic)) %>%
  mutate(SLOA = factor(SLOA, levels = c(0,1),labels = c("No","Yes"))) %>%
  ggplot(aes(x=SLOA, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("Undergraduate research (co-curricula)")
p7<-ipeds %>%
  subset(!is.na(has_tuition_premium)&!is.na(out_state_pct_domestic)) %>%
  mutate(has_tuition_premium = factor(has_tuition_premium, labels = c("No","Yes"))) %>%
  ggplot(aes(x=has_tuition_premium, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("Has tuition premium")
p8<-ipeds %>%
  subset(!is.na(CIP_STEM)&!is.na(out_state_pct_domestic)) %>%
  mutate(CIP_STEM = factor(CIP_STEM, labels = c("No","Yes"))) %>%
  ggplot(aes(x=CIP_STEM, y = out_state_pct_domestic))+
  geom_boxplot()+
  xlab("STEM Degrees Offered")
box<-p1 + p2 + p3 + p4 + p5 + p6 + p7 + p8 + 
  plot_layout(ncol = 4, axes = "collect_y", axis_titles = "collect")&
  scale_y_continuous(name = "Out of State Percentage")

ggsave("work/figures/box1.png",box)
