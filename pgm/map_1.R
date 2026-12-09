
library(ggplot2)
library(dplyr)
library(maps)
library(plotly)

source("pgm/map_data.R")

us_map <- map_data("state")

# Initial map: overall out-of-state enrollment
initial_map <- us_map %>%
  left_join(state_data, by = "region")

# Overall enrollment map
plot_data <- initial_map

p <- ggplot(
  plot_data,
  aes(
    long, lat,
    group = group,
    key = region,
    text = tooltip
  )
) +
  geom_polygon(
    aes(fill = pct),
    color = "white",
    linewidth = 0.3
  ) +
  scale_fill_gradient(
    low = "lightpink",
    high = "darkblue",
    name = "Percentage",
    na.value = "gray90"
  )

# Common formatting
p <- p +
  coord_fixed(1.3) +
  theme_void()

# Interactive Plotly map
p<-ggplotly(
  p,
  tooltip = "text",
  source = "usmap"
) %>%
  layout(clickmode = "event") %>%
  event_register("plotly_click")


p_built <- plotly_build(p)

saveRDS(p_built, "figures/map_ggplotly.rds")