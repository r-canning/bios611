library(tidyverse)
library(ggh4x)
library(ggplot2)
library(dplyr)
library(tidyverse)
library(patchwork)
library(scales)

ipeds <- readRDS("data/ipeds_fin.RDS")

make_plot <- function(data, variables, labels, title) {
  
  data %>%
    select(out_state_pct_domestic, CONTROL, all_of(variables)) %>%
    pivot_longer(
      cols = all_of(variables),
      names_to = "variable",
      values_to = "value"
    ) %>%
    mutate(
      variable = factor(variable, levels = variables)
    ) %>%
    ggplot(aes(
      x = out_state_pct_domestic,
      y = value,
      color = CONTROL
    )) +
    geom_point(alpha = 0.25, size = 1) +
    geom_smooth(
      method = "loess",
      se = TRUE,
      linewidth = 0.8
    ) +
    facet_grid2(
      rows = vars(variable),
      cols = vars(CONTROL),
      scales = "free",
      independent = "none",
      labeller = labeller(variable = labels)
    ) +
    labs(
      title = title,
      x = "Out-of-State Domestic Enrollment (%)",
      y = NULL,
      color = "Institution Control"
    ) +
    theme_minimal() +
    theme(
      strip.text = element_text(face = "bold"),
      strip.text.y.left = element_text(angle = 0),
      strip.placement = "outside",
      legend.position = "bottom",
      plot.title = element_text(face = "bold")
    )
}


p1 <- make_plot(
  ipeds,
  c("ADM_RATE", "SAT_AVG"),
  c(
    ADM_RATE = "Admission Rate",
    SAT_AVG = "Average SAT Score"
  ),
  "Admissions and Selectivity"
)

ipeds$logENDOWpUGDS <- log(ipeds$ENDOWpUGDS)

p2 <- make_plot(
  ipeds,
  c("tuition_diff", "logENDOWpUGDS"),
  c(
    tuition_diff = "Tuition Difference",
    logENDOWpUGDS = "Endowment per Student"
  ),
  "Institutional Financial Resources"
)

p3 <- make_plot(
  ipeds,
  c("STUFACR", "HOUSEpUGDS"),
  c(
    STUFACR = "Student-Faculty Ratio",
    HOUSEpUGDS = "Housing Capacity per Student"
  ),
  "Institutional Structure"
)

p4 <- make_plot(
  ipeds,
  c("RET_PCF", "NPT4"),
  c(
    RET_PCF = "Retention Rate",
    NPT4 = "Average Net Price"
  ),
  "Student Outcomes and Affordability"
)

combined_plot <-p1+p2+p3+p4+plot_layout(nrow=2)
ggsave("figures/plot1.png",combined_plot , width = 8.8, height = 8.8, units = "in")

look<-subset(ipeds,INSTSIZE=="Under 1,000"&CONTROL=="Public",
             select=c("UnitID","INSTNM","CITY","STABBR","ADM_RATE","out_state_pct","total","INSTSIZE"))


p1<-ipeds %>%
  subset(!is.na(INSTSIZE)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=INSTSIZE, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Institution Size") 
p2<-ipeds %>%
  subset(!is.na(SLO6)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=SLO6, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Study Abroad Offered")
p3<-ipeds %>%
  subset(!is.na(ASSOC1)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=ASSOC1, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("NCAA affiliation")
p4<-ipeds %>%
  subset(!is.na(CONTROL)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=CONTROL, y = out_state_pct_domestic))+
  geom_boxplot() +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Institution Control")
p5<-ipeds %>%
  subset(!is.na(LOCALE)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=LOCALE, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Location")
p6<-ipeds %>%
  subset(!is.na(SLOA)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=SLOA, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Undergraduate research")
p7<-ipeds %>%
  subset(!is.na(has_tuition_premium)&!is.na(out_state_pct_domestic)) %>%
  mutate(has_tuition_premium = factor(has_tuition_premium, labels = c("No","Yes")),) %>%
  ggplot(aes(x=has_tuition_premium, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Has tuition premium")
p8<-ipeds %>%
  subset(!is.na(REGION)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=REGION, y = out_state_pct_domestic))+
  geom_boxplot()+
  scale_x_discrete(position="top")+
  theme(axis.text.x = element_text(angle = 45, hjust = 0, vjust = 0))+
  xlab("Region")
box_uni<-p4 + p2 + p3 + p1 + p5 + p8 + p6 + p7 +
  plot_layout(ncol = 4, axes = "collect_y", axis_titles = "collect",guides = "collect")&
  scale_y_continuous(name = "Out of State Percentage")
box_uni
ggsave("figures/box1.png",box_uni, width = 9, height = 6, units = "in")

p1<-ipeds %>%
  subset(!is.na(INSTSIZE)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=INSTSIZE, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Institution Size") 
p2<-ipeds %>%
  subset(!is.na(SLO6)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=SLO6, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Study Abroad Offered")
p3<-ipeds %>%
  subset(!is.na(ASSOC1)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=ASSOC1, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("NCAA affiliation")
p4<-ipeds %>%
  subset(!is.na(CONTROL)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=CONTROL, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot() +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Institution Control")
p5<-ipeds %>%
  subset(!is.na(LOCALE)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=LOCALE, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Location")
p6<-ipeds %>%
  subset(!is.na(SLOA)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=SLOA, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Undergraduate research")
p7<-ipeds %>%
  subset(!is.na(has_tuition_premium)&!is.na(out_state_pct_domestic)) %>%
  mutate(has_tuition_premium = factor(has_tuition_premium, labels = c("No","Yes")),
         CONTROL = factor(CONTROL,labels = c("Public","Private"))) %>%
  ggplot(aes(x=has_tuition_premium, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(labels = label_wrap(6),position="top")+
  xlab("Has tuition premium")
p8<-ipeds %>%
  subset(!is.na(REGION)&!is.na(out_state_pct_domestic)) %>%
  ggplot(aes(x=REGION, y = out_state_pct_domestic, fill = CONTROL))+
  geom_boxplot(position = position_dodge(width = 0.8),
               alpha = 0.7) +
  scale_x_discrete(position="top")+
  theme(axis.text.x = element_text(angle = 45, hjust = 0, vjust = 0))+
  xlab("STEM Degrees Offered")
box<-p4 + p2 + p3 + p1 + p5 + p8 + p6 + p7 + 
  plot_layout(ncol = 4, axes = "collect_y", axis_titles = "collect",guides = "collect")&
  scale_y_continuous(name = "Out of State Percentage")
box
ggsave("figures/box2.png",box, width = 9, height = 6, units = "in")
