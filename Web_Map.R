# Project Title: Site Suitability Analysis for Sustainable Housing in Exeter
# Builds the interactive web map as a static page (docs/index.html) for GitHub Pages.
# The map shows the outputs of Site_Suitability_Analysis.R, so run that script first.
# Date: December 2026 (replaces the Shiny app, which loaded slowly in the browser)

# Load libraries
library(leaflet)
library(sf)
library(raster)
library(RColorBrewer)
library(htmlwidgets)

## Load the data produced by Site_Suitability_Analysis.R
# Vectors (already in EPSG:4326)
schools    <- st_read("Shiny_Schools.gpkg", quiet = TRUE)
markets    <- st_read("Shiny_Markets.gpkg", quiet = TRUE)
healthcare <- st_read("Shiny_Healthcare.gpkg", quiet = TRUE)
flood_zone <- st_read("Shiny_FloodZones.gpkg", quiet = TRUE)

# Rasters (already in EPSG:4326)
final_score     <- raster("Shiny_Final_Score.tif")
amenity_density <- raster("Shiny_Amenity_Density.tif")
slope_analysis  <- raster("Shiny_Slope_Analysis.tif")

## Define colour palettes for the rasters
pal_score <- colorNumeric(
  palette = c("#FFFFFF00", "#FDBF6F", "#FFF7BC", "#A6D96A", "#1A9850"),
  domain = c(0, 4),
  na.color = "transparent"
)

pal_density <- colorNumeric("Blues", domain = c(0, 4), na.color = "transparent")

pal_slope <- colorNumeric(
  palette = c("#D95F02", "#FFFFFF00"),
  domain = c(0, 1),
  na.color = "transparent"
)

## Build the Leaflet map
map_title <- "<strong>Site Suitability Analysis</strong><br>Sustainable Housing Developments in Exeter, Devon"

web_map <- leaflet() %>%
  addMapPane("topPoints", zIndex = 450) %>%
  setView(lng = -3.5300, lat = 50.7200, zoom = 12) %>%

  # Base maps (User can toggle between these). None needs an API key.
  # The grey map is the default because it does not compete with the score colours.
  addProviderTiles(providers$Esri.WorldGrayCanvas, group = "Grey Map") %>%
  addProviderTiles(providers$OpenStreetMap, group = "OpenStreetMap") %>%
  addProviderTiles(providers$Esri.WorldImagery, group = "Satellite Imagery") %>%

  # Display the processed suitability, density, and slope grids on the map
  addRasterImage(slope_analysis, colors = pal_slope, opacity = 0.6, group = "Slope Constraint", project = FALSE) %>%
  addRasterImage(amenity_density, colors = pal_density, opacity = 0.8, group = "Amenity Density", project = FALSE) %>%
  addRasterImage(final_score, colors = pal_score, opacity = 0.85, group = "Suitability Score", project = FALSE) %>%

  # Display the environmental flood constraints as a transparent blue vector layer
  addPolygons(data = flood_zone, color = "transparent", fillColor = "#3182bd", fillOpacity = 0.4, group = "Flood Zones") %>%

  # Draw Schools, Markets, and Healthcare as high-priority, clickable dots for popups
  addCircleMarkers(data = schools, color = "#08519c", radius = 9, stroke = TRUE, weight = 3,
                   fillOpacity = 0.9, popup = ~name, group = "Schools",
                   options = pathOptions(pane = "topPoints")) %>%

  addCircleMarkers(data = markets, color = "#54278f", radius = 9, stroke = TRUE, weight = 3,
                   fillOpacity = 0.9, popup = ~name, group = "Markets",
                   options = pathOptions(pane = "topPoints")) %>%

  addCircleMarkers(data = healthcare, color = "#a50f15", radius = 9, stroke = TRUE, weight = 3,
                   fillOpacity = 0.9, popup = ~name, group = "Healthcare",
                   options = pathOptions(pane = "topPoints")) %>%

  ## Legends
  # 1. Final Score Legend
  addLegend(colors = c("transparent", "#FDBF6F", "#FFF7BC", "#A6D96A", "#1A9850"),
            labels = c("Unsuitable", "1 Amenity", "2 Amenities", "3 Amenities", "Fully Sustainable (4)"),
            title = "Suitability Score", position = "bottomright", group = "Suitability Score") %>%

  # 2. Amenity Density Legend
  addLegend(colors = RColorBrewer::brewer.pal(5, "Blues"),
            labels = c("0 Amenities", "1 Amenity", "2 Amenities", "3 Amenities", "4 Amenities"),
            title = "Amenity Density", position = "bottomleft", group = "Amenity Density") %>%

  # 3. Slope Legend
  addLegend(colors = c("#D95F02", "transparent"),
            labels = c("> 10° (Steep)", "< 10° (Flat)"),
            title = "Slope Constraint", position = "bottomleft", group = "Slope Constraint") %>%

  # 4. Flood Zone Legend
  addLegend(colors = "#3182bd", labels = "Flood-Prone Area",
            title = "Flood Risk", position = "bottomleft", group = "Flood Zones") %>%

  # Map title
  addControl(html = map_title, position = "topleft") %>%

  ## Layer Control
  addLayersControl(
    # Users can only pick ONE base group at a time
    baseGroups = c("Grey Map", "OpenStreetMap", "Satellite Imagery"),

    # Enable User to check/uncheck as many of these as they want
    overlayGroups = c(
      "Suitability Score",
      "Amenity Density",
      "Slope Constraint",
      "Flood Zones",
      "Schools",
      "Markets",
      "Healthcare"
    ),
    options = layersControlOptions(collapsed = FALSE)
  ) %>%
  hideGroup(c("Amenity Density", "Slope Constraint", "Flood Zones", "Schools", "Markets", "Healthcare"))

## Save the map as a static web page for GitHub Pages
# The page and its "lib" folder go in docs/, next to the CNAME file for the custom domain
dir.create("docs", showWarnings = FALSE)
saveWidget(web_map, file = file.path(getwd(), "docs", "index.html"),
           selfcontained = FALSE, libdir = "lib",
           title = "Site Suitability Analysis for Sustainable Housing Developments in Exeter, Devon")

print("Success: Web map saved to docs/index.html")
