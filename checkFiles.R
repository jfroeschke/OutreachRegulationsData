# Alabama_Alps_Reef <- readRDS("RegAreas_All_RDS/Alabama_Alps_Reef.rds")
# 
# Alabama_Alps_Reef <- sf::st_make_valid(Alabama_Alps_Reef)
# 
# # 2. Filter out any resulting NA geometries
# clean_Alabama_Alps_Reef <- clean_Alabama_Alps_Reef[is.finite(sf::st_area(clean_Alabama_Alps_Reef )), ]
# 
# leaflet() %>%
#   addPolygons(
#     data = clean_Alabama_Alps_Reef)


library(sf)
library(dplyr)

# Create output folder if it doesn't exist
if(!dir.exists("RegAreas_All_RDS_clean")){
  dir.create("RegAreas_All_RDS_clean")
}

# List all RDS files
rds_files <- list.files("RegAreas_All_RDS", pattern = "\\.rds$", full.names = TRUE)

# Function to clean one layer
clean_sf_layer <- function(rds_path, keep_cols = c("Name", "Species_Gr", "Recreation", "Commercial")) {
  sf_obj <- readRDS(rds_path) %>%
    st_make_valid() %>%
    filter(is.finite(st_area(.)))  # remove NA geometries
  
  # Keep only essential columns + geometry
  keep_cols <- c(keep_cols, "geometry")
  sf_obj <- sf_obj %>% select(any_of(keep_cols))
  
  # Add dummy column if only geometry remains
  if (ncol(sf_obj) <= 1) sf_obj$dummy <- tools::file_path_sans_ext(basename(rds_path))
  
  return(sf_obj)
}

# Loop over all files and save cleaned RDS
for(rds_path in rds_files) {
  cleaned_sf <- clean_sf_layer(rds_path)
  
  # Construct output path
  out_path <- file.path("RegAreas_All_RDS_clean", basename(rds_path))
  
  # Save cleaned sf object
  saveRDS(cleaned_sf, out_path)
  
  cat("Saved cleaned layer:", out_path, "\n")
}



x <- readRDS("RegAreas_All_RDS_clean/Reef_Fish_Stressed_Area.rds")
leaflet() %>%
  addPolygons(
    data = x)
