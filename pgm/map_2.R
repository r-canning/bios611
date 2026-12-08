# Origin-state map for selected destination
selected_map <- us_map %>%
  left_join(
    origin_map_data %>%
      filter(STABBR == "UT") %>%
      select(region, total_freshmen, origin_tooltip),
    by = "region"
  ) %>%
  mutate(
    is_destination = region == "utah"
  )

p <- ggplot(
  selected_map,
  aes(
    long, lat,
    group = group,
    key = region,
    text = origin_tooltip
  )
) +
  geom_polygon(
    aes(fill = total_freshmen),
    color = "white",
    linewidth = 0.3
  ) +
  geom_polygon(
    data = selected_map %>% filter(is_destination),
    fill = NA,
    color = "red",
    linewidth = 1.2
  ) +
  scale_fill_gradient(
    low = "lightpink",
    high = "darkblue",
    name = "Out-of-State\nFreshmen",
    na.value = "gray90",
    limits = c(
      0,
      max(
        selected_map$total_freshmen[
          selected_map$region != "utah"
        ],
        na.rm = TRUE
      )
    )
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

saveRDS(p_built, "figures/map2_ggplotly.rds")