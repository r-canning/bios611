library(readr)
library(dplyr)
library(stringr)
ipeds1 <- read_csv("work/rawdata/ipedsData_11-11-2026---1.csv")
ipeds2 <- read_csv("work/rawdata/ipedsData_11-11-2026---2.csv")
ipeds3 <- read_csv("work/rawdata/ipedsData_11-11-2026---3.csv")
ipeds4 <- read_csv("work/rawdata/ipedsData_11-11-2026---4.csv")

ipedsa <- rbind(ipeds1,ipeds2)
ipedsa <- rbind(ipedsa,ipeds3)
ipedsa <- rbind(ipedsa,ipeds4)

ipeds1b <- read_csv("work/rawdata/ipedsData_11-25-2026---1.csv")
ipeds2b <- read_csv("work/rawdata/ipedsData_11-25-2026---2.csv")
ipeds3b <- read_csv("work/rawdata/ipedsData_11-25-2026---3.csv")
ipeds4b <- read_csv("work/rawdata/ipedsData_11-25-2026---4.csv")

ipedsb <- rbind(ipeds1b,ipeds2b)
ipedsb <- rbind(ipedsb,ipeds3b)
ipedsb <- rbind(ipedsb,ipeds4b)


ipeds1c <- read_csv("work/rawdata/ipedsData_11-26-2026---1.csv")
ipeds2c <- read_csv("work/rawdata/ipedsData_11-26-2026---2.csv")
ipeds3c <- read_csv("work/rawdata/ipedsData_11-26-2026---3.csv")
ipeds4c <- read_csv("work/rawdata/ipedsData_11-26-2026---4.csv")

ipedsc <- rbind(ipeds1c,ipeds2c)
ipedsc <- rbind(ipedsc,ipeds3c)
ipedsc <- rbind(ipedsc,ipeds4c)

ipeds <- merge(ipedsa, subset(ipedsb, select = -c(`Institution Name`)), by.x="UnitID", by.y="UnitID")
ipeds <- merge(ipeds, subset(ipedsc, select = -c(`Institution Name`)), by.x="UnitID", by.y="UnitID")

ipeds <- unique(ipeds)

raw <- read_csv("work/rawdata/MERGED2024_25_PP.csv")
dict_sub <- readRDS("work/data/dict_sub.RDS")



names(ipeds)[33:84] <- sub(".*\\((.*)\\).*", "\\1", names(ipeds)[33:84])
names(ipeds)[33:84] <-gsub(" ", "_",gsub("-", "_",sub("\\s*\\([^()]*\\)$", "", names(ipeds)[33:84])))

names(ipeds)[15:19] <- sub(".*\\((.*)\\).*", "\\1", names(ipeds)[15:19])
names(ipeds)[15:19] <-gsub(" ", "_",gsub("-", "_",sub("\\s*\\([^()]*\\)$", "", names(ipeds)[15:19])))

names(ipeds)[2:14] <- gsub(" ", "_",gsub("-", "_",sub("\\s*\\([^()]*\\)$", "", names(ipeds)[2:14])))
names(ipeds)[20:32] <- gsub(" ", "_",gsub("-", "_",sub("\\s*\\([^()]*\\)$", "", names(ipeds)[20:32])))
names(ipeds)[c(86:179,257,258)] <- gsub(" ", "_",gsub("-", "_",sub("\\s*\\([^()]*\\)$", "", names(ipeds)[c(86:179,257,258)])))

# Identify CTOTALT variables
ctotal_cols <- names(ipeds)[str_detect(names(ipeds), "CTOTALT")]

# Extract CIPCODE and AWLEVEL from column names
cip_code <- str_match(ctotal_cols,"CIPCODE\\s*=\\s*(\\d+)")[, 2]
awlevel <- str_match(ctotal_cols,"AWLEVEL\\s*=\\s*(\\d+)")[, 2]

# Create readable names
cip_name <- ifelse(
  as.integer(cip_code) == 99,
  "all",
  sprintf("cip%02d", as.integer(cip_code))
)

award_name <- recode(awlevel,"12" = "total","5" = "bach")
new_names <- paste("degrees",award_name,cip_name,sep = "_")

# Preview the changes
rename_lookup <- data.frame(
  old_name = ctotal_cols,
  new_name = new_names
)

# Apply renaming
names(ipeds)[match(ctotal_cols, names(ipeds))] <-
  make.unique(new_names)

ipeds <- subset(ipeds, select = -c(Students_from_the_full_time_adjusted_fall_2023_cohort_enrolled_in_fall_2024, 
                                   Students_from_the_part_time_adjusted_fall_2023_cohort_enrolled_in_fall_2024,
                                   Inclusions_to_the_part_time_fall_2023_cohort,
                                   Exclusions_from_part_time_fall_2023_cohort,
                                   Inclusions_to_the_full_time_fall_2023_cohort,
                                   Exclusions_from_full_time_fall_2023_cohort))


raw_sub <- subset(raw, select = dict_sub$`VARIABLE NAME`)
                               
all <- merge(ipeds, raw_sub, by.x="UnitID", by.y="UNITID", all.x = TRUE)  
all <- subset(all, !(STABBR %in% c("AS","GU","MP","PR","FM","VI","MH")))

state <- all[,c(1,27:77,260)]

state_cols <- c(
  "AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE", "DC", "FL",
  "GA", "HI", "ID", "IL", "IN", "IA", "KS", "KY", "LA", "ME",
  "MD", "MA", "MI", "MN", "MS", "MO", "MT", "NE", "NV", "NH",
  "NJ", "NM", "NY", "NC", "ND", "OH", "OK", "OR", "PA", "RI",
  "SC", "SD", "TN", "TX", "UT", "VT", "VA", "WA", "WV", "WI",
  "WY"
)

colnames(state)[2:52]<-state_cols


state_count <- state %>%
  rowwise() %>%
  mutate(
    in_state = get(STABBR),
    out_state = rowSums(across(all_of(state_cols)), na.rm = TRUE) - in_state,
    total = in_state+out_state,
    in_state_pct = in_state/total,
    out_state_pct = out_state/total
  ) %>%
  ungroup()


all2 <- merge(all, state_count[,c(1,54:58)], by="UnitID", all.x = TRUE)


saveRDS(all2, "work/data/ipeds_state.RDS")
