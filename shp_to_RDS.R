## shp to RDS

## shp to RDS

library(sf)
library(dplyr)
library(tidyr)
library(tools) # For file path manipulation

input_folder  <- "RegAreas_All"  # folder with all .shp files
output_folder <- "RegAreas_All_RDS"        # folder to save .RDS files

# Create output folder if it doesn't exist
if(!dir.exists(output_folder)) dir.create(output_folder)


sanitize_sf <- function(data) {
  
  # 1. Transform CRS to WGS84 (EPSG:4326) for Leaflet compatibility
  if (sf::st_crs(data) != 4326) {
    data <- sf::st_transform(data, 4326)
  }
  
  # 2. Make geometry valid (fixes self-intersections)
  data <- sf::st_make_valid(data)
  
  # 3. Remove empty or NA geometries 
  # (Prevents crashes when calculating bounds for NA objects)
  data <- data[!sf::st_is_empty(data), ]
  
  # 4. Replace NAs in non-geometry attribute columns 
  # (Prevents Leaflet crashes when auto-generating popups/colors from NA data)
  data <- data %>%
    # Replace character NAs with "No Value"
    dplyr::mutate(across(where(is.character), ~tidyr::replace_na(., "No Value"))) %>%
    # Replace numeric NAs with 0
    dplyr::mutate(across(where(is.numeric), ~tidyr::replace_na(., 0)))
  
  return(data)
}

# Load files list
rds_files <- list.files(rds_base_dir, pattern = "\\.RDS$", full.names = TRUE)

# --- MODIFIED: Load and sanitize each file ---
sf_list <- lapply(rds_files, function(f) {
  data <- readRDS(f)
  
  # Only attempt sanitization if the object is confirmed to be an sf object
  if (inherits(data, "sf")) {
    # The readRDS data is passed directly to the sanitizer
    return(sanitize_sf(data)) 
  } else {
    warning(paste0("Skipping sanitization for non-sf object: ", f))
    return(data)
  }
})

# Assign names and load into the environment (your original logic)
names(sf_list) <- tools::file_path_sans_ext(basename(rds_files))

for (i in seq_along(sf_list)) {
  # The objects assigned here are now fully cleaned
  assign(names(sf_list)[i], sf_list[[i]])
}


# 3. Loop through the list and save each object
for (name in names(sf_list)) {
  
  # a. Get the sf object from the list
  sf_object <- sf_list[[name]]
  
  # b. Construct the full output path (e.g., "RegAreas_All_RDS/The_Edges.rds")
  output_file <- file.path(output_folder, paste0(name, ".rds"))
  
  # c. Export the cleaned sf object
  saveRDS(sf_object, output_file)
  
  message(paste("Exported:", output_file))
}
########################







# shapefiles <- list.files(input_folder, pattern = "\\.shp$", full.names = TRUE)
# 
# for (i in shapefiles) {
#   
#   # Read shapefile
#   sf_data <- st_read(i, quiet = TRUE)
#   
#   # Construct RDS file name
#   rds_name <- paste0(output_folder, "/", tools::file_path_sans_ext(basename(i)), ".RDS")
#   
#   # Save as RDS
#   saveRDS(sf_data, rds_name)
#   
#   message("Saved: ", rds_name)
# }
