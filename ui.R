## ui

library(shiny)
library(leaflet)

fluidPage(
  titlePanel("Gulf Management Areas"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "species_select",
        "Select Species Group:",
        choices = c("Reef Fish","Shrimp","Spiny Lobster","Mackerel/Cobia"),
        selected = "Reef Fish",
        multiple = TRUE
      ),
      radioButtons(
        "use_type",
        "Select Use Type:",
        choices = c("Recreational", "Commercial", "Both"),
        selected = "Both"
      )
    ),
    mainPanel(
      leafletOutput("map", height = 600)
    )
  )
)
