library(shiny)
library(plotly)
library(ggplot2)
library(dplyr)
library(tidyr)
library(stringr)
library(maps)

# Load data
ipeds <- readRDS("~/work/data/ipeds_fin.RDS")

ipeds_state <- readRDS("~/work/data/ipeds_state.RDS")

# Select state enrollment variables
state_cols <- colnames(ipeds_state)[27:77]

ipeds_state <- ipeds_state %>%
  select(UnitID, any_of(state_cols))

# Combine datasets
ipeds2 <- ipeds %>%
  left_join(ipeds_state, by = "UnitID")

origin_data <- ipeds2 %>%
  select(UnitID, INSTNM, STABBR, any_of(state_cols)) %>%
  pivot_longer(
    cols = starts_with("EF2024C__"),
    names_to = "origin_state",
    values_to = "freshmen"
  ) %>%
  mutate(
    origin_state = str_remove(origin_state, "EF2024C__"),
    origin_state = str_replace_all(origin_state, "_", " ")
  )

# Calculate institution-level out-of-state percentages
institution_data <- ipeds %>%
  filter(
    !is.na(RMOUSTTN),
    !is.na(RMINSTTN),
    (RMOUSTTN + RMINSTTN) > 0
  ) %>%
  mutate(
    out_pct = RMOUSTTN / (RMOUSTTN + RMINSTTN) * 100
  )

# Top three origin states for each institution
top_origins <- origin_data %>%
  filter(!is.na(freshmen), freshmen > 0) %>%
  group_by(UnitID) %>%
  slice_max(freshmen, n = 3, with_ties = FALSE) %>%
  summarise(
    origins = paste0(
      origin_state, " (",
      format(freshmen, big.mark = ","), ")",
      collapse = ", "
    ),
    .groups = "drop"
  )

# Top five institutions in each destination state
top_institutions <- institution_data %>%
  left_join(top_origins, by = "UnitID") %>%
  group_by(STABBR) %>%
  slice_max(out_pct, n = 5, with_ties = FALSE) %>%
  summarise(
    top_inst = paste0(
      row_number(), ". ",
      INSTNM, " (",
      round(out_pct, 1), "%)",
      "<br>&nbsp;&nbsp;From: ", origins,
      collapse = "<br>"
    ),
    .groups = "drop"
  )

# Calculate state-level enrollment percentages
state_data <- institution_data %>%
  group_by(STABBR) %>%
  summarise(
    total_out = sum(RMOUSTTN),
    total_in = sum(RMINSTTN),
    .groups = "drop"
  ) %>%
  mutate(
    pct = total_out / (total_out + total_in) * 100,
    region = tolower(state.name[match(STABBR, state.abb)])
  ) %>%
  left_join(top_institutions, by = "STABBR") %>%
  mutate(
    tooltip = paste0(
      "<b>", STABBR, "</b>",
      "<br>Overall out-of-state: ", round(pct, 1), "%",
      "<br><br><b>Top Institutions</b><br>",
      top_inst
    )
  )

state_lookup <- tibble(
  origin_state = state.name,
  origin_abbr = state.abb
) %>%
  bind_rows(
    tibble(
      origin_state = "District of Columbia",
      origin_abbr = "DC"
    )
  )

# Total freshmen from each origin state
origin_totals <- origin_data %>%
  group_by(STABBR, origin_state) %>%
  summarise(
    total_freshmen = sum(freshmen, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    region = tolower(origin_state)
  )

# Top five institutions contributing freshmen
origin_tooltips <- origin_data %>%
  filter(!is.na(freshmen), freshmen > 0) %>%
  group_by(STABBR, origin_state) %>%
  slice_max(freshmen, n = 5, with_ties = FALSE) %>%
  summarise(
    schools = paste0(
      INSTNM, " (",
      format(freshmen, big.mark = ","), ")",
      collapse = "<br>"
    ),
    .groups = "drop"
  ) %>%
  mutate(
    region = tolower(origin_state)
  )

# Combine totals and institution details
origin_map_data <- origin_totals %>%
  left_join(
    origin_tooltips %>%
      select(STABBR, region, schools),
    by = c("STABBR", "region")
  ) %>%
  mutate(
    origin_tooltip = paste0(
      "<b>Origin: ", str_to_title(region), "</b>",
      "<br>Incoming freshmen: ",
      format(total_freshmen, big.mark = ","),
      "<br><br><b>Top Institutions:</b><br>",
      schools
    )
  )

us_map <- map_data("state")


