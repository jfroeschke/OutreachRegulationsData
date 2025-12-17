

function(input, output, session) {
  
  # ----- Gulf Council color palette -----
  species_colors <- c(
    "Reef Fish" = "#004477",
    "Shrimp" = "#FF9933",
    "Spiny Lobster" = "#CC0033",
    "Mackerel/Cobia" = "#009966"
  )
  
  # ----- Reactive: subset layers based on user selection -----
  filtered_layers <- reactive({
    req(input$species_select, input$use_type)
    
    # Filter metadata
    sel_layers <- layer_meta %>%
      filter(Species_Gr %in% input$species_select) %>%
      filter(
        input$use_type == "Both" |
          (input$use_type == "Recreational" & Recreation == "yes") |
          (input$use_type == "Commercial" & Commercial == "yes")
      )
    
    # Return list of sf objects
    layers_list[sel_layers$RDS_name]
  })
  
  # ----- Initial Leaflet map -----
  output$map <- renderLeaflet({
    leaflet() %>% 
      leaflet.esri::addEsriBasemapLayer("Imagery") %>%
      fitBounds(gulf_bounds$lng1, gulf_bounds$lat1, gulf_bounds$lng2, gulf_bounds$lat2)
  })
  
  # ----- Observer to update polygons -----
  observe({
    map <- leafletProxy("map") %>% clearShapes() %>% clearControls()
    
    flayers <- filtered_layers()
    
    for(nm in names(flayers)) {
      sf_obj <- flayers[[nm]]
      
      # Ensure at least one column for popup
      if(ncol(sf_obj) <= 1) sf_obj$dummy <- nm
      popup_col <- if("Name" %in% colnames(sf_obj)) {
        paste0(
          "<b>", sf_obj$Name, "</b><br>",
          "Species: ", sf_obj$Species_Gr, "<br>",
          "Recreational: ", sf_obj$Recreation, "<br>",
          "Commercial: ", sf_obj$Commercial
        )
      } else sf_obj$dummy
      
      # Assign color based on species
      col <- species_colors[sf_obj$Species_Gr]
      col[is.na(col)] <- "gray"
      
      map <- map %>% addPolygons(
        data = sf_obj,
        color = "black",          # polygon border
        weight = 1,
        #fillColor = col,
        fillColor = "green",
        fillOpacity = 0.2,
        popup = popup_col,
        highlightOptions = highlightOptions(
          weight = 3,
          color = "#FFFF33",
          bringToFront = TRUE
        )
      )
    }
    
    # Add dynamic legend for species currently on map
    species_in_map <- unique(layer_meta$Species_Gr[layer_meta$Species_Gr %in% input$species_select])
    if(length(species_in_map) > 0) {
      map <- map %>% addLegend(
        position = "bottomright",
        colors = species_colors[species_in_map],
        labels = species_in_map,
        title = "Species Group"
      )
    }
  })
}