# Site Suitability Analysis for Sustainable Housing Developments in Exeter, Devon

For any housing development to be termed "sustainable", it must be environmentally fit (i.e., safe from flooding and terrain risks) and socially accessible (i.e., within proximity to existing infrastructural developments).

This study focused on Exeter, a city in Devon, South-West England with a population of 130,700 at the 2021 Census. In 2021, Exeter was home to around 19.8 people per football pitch-sized (approximately 7,140sqm) piece of land, compared with 17.9 in 2011. This area was among the top 25% most densely populated English local authority areas at the last census (How life has changed in Exeter: Census 2021). 

Exeter is a perfect case study for the need to create balance between housing needs, social equity and environmental protection. It is well-known for complex topography that ranges from the low-lying and flood-prone valley of the River Exe to the steep gradients of the northern hills such as Pennsylvania and Exwick.

It was first built in December 2025 and extended in March 2026 with walking distances along the street network and an interactive web app.

## Method

The study area is the extent of one 5 km by 5 km LiDAR tile (25 km²) covering central Exeter, from 290000 to 295000 E and 90000 to 95000 N on the British National Grid (EPSG:27700).

The model was a multi-criteria decision analysis using a simplified weighted linear combination:

**Final score = (Roads + Schools + Markets + Healthcare) x (Flood x Slope)**

- **Constraints:** land inside any Risk of Flooding from Rivers and Sea band (High, Medium, Low or Very Low), or steeper than 10 degrees, scored 0. A constraint of 0 made the final score 0.
- **Amenities:** each scored 1 when within its threshold and 0 when beyond it.

| Amenity | OpenStreetMap features | Distance | Threshold |
|---|---|---|---|
| Roads | Roads, streets, footways, paths, cycleways, steps and tracks | Straight line | 1,000 m |
| Schools | Schools | Walking distance along the street network | 2,000 m |
| Markets | Supermarkets and convenience stores | Walking distance along the street network | 1,200 m |
| Healthcare | Doctors, clinics, hospitals and pharmacies | Walking distance along the street network | 1,200 m |

- Walking distances were computed with the dodgr R package on a pedestrian-weighted street network, from the centre of every 10 m by 10 m grid square in the study area to the nearest amenity.
- The 1 m DTM was aggregated to 10 m for the distance calculations.
- Unnamed OpenStreetMap features were removed, which left only real, named schools, shops and healthcare sites.

## Key findings

- About 42% of the study area was ruled out by the constraints: about 22% by flood risk along the River Exe and about 20% by slopes steeper than 10 degrees.
- Of the land that passes both constraints, about 73% was within reach of all four amenities.
- In this model, flood risk and terrain ruled out far more land than distance to amenities did.
- Across all the 10 m grid squares, the median walking distance to the nearest school was about 700 m.

## Limitations

- Distance to roads was still a straight line, so it measured nearness to the network, not to a bus stop or a service.
- Every 10 m grid square was within 1,000 m of a road or path, so the road criterion was met everywhere and did not separate one location from another. In practice, the differences in score came from schools, markets and healthcare.
- Every amenity had the same weight, and each threshold was a single cut-off rather than a gradual score.
- The flood constraint uses the Environment Agency's Risk of Flooding from Rivers and Sea. Surface water flooding is published as a separate dataset (Risk of Flooding from Surface Water) and was not included.
- All four risk bands, including Very Low (less than a 0.1% chance each year), were treated as no-build. This was a cautious choice, as planning policy generally treats land below that level of river and sea flood risk as low probability.

## Files

# Data
- Exeter_DTM_1m.tif - LiDAR Composite Digital Terrain Model (DTM), 1 m resolution (2022)
- rofrs_4band_Exeter.shp - Risk of Flooding from Rivers and Sea shapefile  
	The two datasets were sourced from https://environment.data.gov.uk
- Roads and paths, schools, supermarkets and convenience stores, and healthcare sites (doctors, clinics, hospitals and pharmacies) were retrieved from OpenStreetMap through the Overpass API with the osmdata R package 

The remaining raster and vector files in the repository were produced from the analysis, and they provide the final data for the web app. 

# Scripts
- The "Site_Suitability_Analysis" is the R script used for data processing, analysis, and map generation.

- Web_Map.R builds the interactive web map from those files and saves it as a static page in the docs folder, which GitHub Pages publishes.

Open the web app at https://site-suitability.michaelopeoluwa.com.

## How to Replicate the Analysis 
- Start RStudio and set the project folder as your working directory.
- Install the required packages by running this in the console:
  ```r
  install.packages(c("sf", "terra", "osmdata", "tmap", "tidyverse", "sfnetworks", "tidygraph", "dodgr", "maptiles"))
  ```
- Run `Site_Suitability_Analysis.R` without changing file paths.
- To rebuild the web map, also install `leaflet`, `raster`, `RColorBrewer` and `htmlwidgets`, then run `Web_Map.R`. Open `docs/index.html` in a browser to view it locally.

## Outputs
The "Outputs" folder contains the maps produced from the analysis in RStudio.

## References
Department for Environment, Food & Rural Affairs (2024) Survey Data Download (LiDAR) and Risk of Flooding from Rivers and Sea (RoFRS). Available at: https://environment.data.gov.uk/ (Accessed: 28 November 2025).

Hijmans, R. J. (2024) terra: Spatial Data Analysis. R package version 1.7-71. Available at: https://cran.r-project.org/package=terra (Accessed: 28 November 2025).

Nash, A. (2019) National population projections: 2018-based. Office for National Statistics. Available at: https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationprojections/bulletins/nationalpopulationprojections/2018based/previous/v2 (Accessed: 30 November 2025).

Office for National Statistics (2021) How life has changed in Exeter: Census 2021. Available at: https://www.ons.gov.uk/visualisations/censusareachanges/E07000041/ (Accessed: 30 November 2025).

OpenStreetMap Contributors (2025) Planet dump. Available at: https://planet.osm.org (Accessed: 25 November 2025).

Padgham, M., Rudis, B., Lovelace, R. and Salmon, M. (2024) osmdata: Import 'OpenStreetMap' Data as Simple Features or Spatial Objects. R package version 0.2.5. Available at: https://cran.r-project.org/package=osmdata (Accessed: 25 November 2025).

Pebesma, E. (2018) 'Simple Features for R: Standardized Support for Spatial Vector Data', The R Journal, 10(1), pp. 439-446.

Prochorskaite, A., Couch, C., Malys, N. and Maliene, V. (2016) 'Housing stakeholder preferences for the “Soft” features of sustainable and healthy housing design in the UK', International Journal of Environmental Research and Public Health, 13(1), p. 111.

R Core Team (2024) R: A Language and Environment for Statistical Computing. Vienna, Austria: R Foundation for Statistical Computing. Available at: https://www.R-project.org/ (Accessed: 28 November 2025).
Savills (2025) English Housing Supply Update Q2 2025. Available at: https://www.savills.co.uk/research_articles/229130/380149-0 (Accessed: 30 November 2025).

Tennekes, M. (2018) 'tmap: Thematic Maps in R', Journal of Statistical Software, 84(6), pp. 1-39.

Wickham, H. et al. (2019) 'Welcome to the Tidyverse', Journal of Open Source Software, 4(43), p. 1686.
