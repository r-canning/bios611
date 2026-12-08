library(shiny)

ui <- fluidPage(
  numericInput("n", "Number of observations", 100),
  plotOutput("plot")
)

server <- function(input, output, session) {
  output$plot <- renderPlot({
    hist(rnorm(input$n))
  })
}

shinyApp(ui, server)
