##


library(shiny)
library(leaflet)
library(dplyr)
library(sf)
library(leaflet.esri)

# ----- Load cleaned RDS layers -----
rds_files <- list.files("RegAreas_All_RDS_clean", pattern = "\\.rds$", full.names = TRUE)

## remove hogish
rds_files <- rds_files[-10]

# Create a named list of sf objects
layers_list <- lapply(rds_files, readRDS)
names(layers_list) <- tools::file_path_sans_ext(basename(rds_files))

# # Build metadata dataframe for filtering
# layer_meta <- do.call(rbind, lapply(names(layers_list), function(nm) {
#   sf_obj <- layers_list[[nm]]
#   data.frame(
#     RDS_name = nm,
#     Species_Gr = unique(sf_obj$Species_Gr),
#     Recreation = unique(sf_obj$Recreation),
#     Commercial = unique(sf_obj$Commercial),
#     stringsAsFactors = FALSE
#   )
# }))
# 
# 
# write.csv(layer_meta, "layer_meta.csv", row.names=FALSE)

layer_meta <- read.csv("layer_meta.csv")

layer_meta <- subset(layer_meta, RDS_name!="Gulf_Hogfish_Management_Area")

# Gulf bounds
gulf_bounds <- list(lng1 = -98, lat1 = 23, lng2 = -81, lat2 = 34)


# Gulf Council palette
species_colors <- c(
  "Reef Fish" = "#004477",
  "Shrimp" = "#FF9933",
  "Spiny Lobster" = "#CC0033",
  "Mackerel/Cobia" = "#009966"
)
