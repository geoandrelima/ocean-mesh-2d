# Southern Brazil ADCIRC mesh

Final mesh files and MATLAB script for the unstructured ADCIRC+SWAN mesh of the southern Brazilian coast, with high resolution around Santa Catarina Island. It was built with the [OceanMesh2D](https://github.com/CHLNDDEV/OceanMesh2D) toolbox for the study by [de Lima et al. (2020)](https://doi.org/10.3390/w12123538).

## Mesh files

The final mesh from the paper is in [`mesh/`](mesh). To reproduce the simulations, use these files directly.

| File | Contents |
| --- | --- |
| [`mesh/fort.14`](mesh/fort.14) | ADCIRC grid: 116,695 nodes and 229,904 elements, with depths and boundaries (longitude and latitude in degrees, depths in meters, positive down) |
| [`mesh/fort.13`](mesh/fort.13) | Nodal attributes: Manning's n at the sea floor and primitive weighting in the continuity equation (tau0) |

The run control file (`fort.15`) and the wind and pressure forcing are not included.

## Script

[`southern_brazil_mesh_creation.m`](southern_brazil_mesh_creation.m) shows how the mesh was designed. It builds five nested domains, locks the shoreline, extends two domains over land, interpolates depths and sets the boundaries.

| Domain | Target element size | Notes |
| --- | --- | --- |
| Continental | 20-50 km | |
| Regional | 1.8-8 km | |
| Santa Catarina | 600-1800 m | |
| Florianopolis | 150-800 m | Refined along channels (thalwegs), extended over land |
| Ingleses | 20-100 m | Extended over land |

Running the script will give a similar mesh, not an identical one. OceanMesh2D places its starting points at random, and some boundaries are picked by hand. Use `mesh/fort.14` when you need the exact mesh.

## Requirements

- MATLAB with the Mapping Toolbox (for `shaperead`)
- [OceanMesh2D](https://github.com/CHLNDDEV/OceanMesh2D) (Roberts et al., 2019)

**OceanMesh2D version:** the exact version used was not recorded. The coastline files date from March 2020, the month [V3.0.0](https://github.com/CHLNDDEV/OceanMesh2D/tree/V3.0.0) was released (17 March 2020), so that release is a reasonable starting point. The script has not been tested with newer versions.

## Input data

The input files are too large for GitHub. The paper used these sources:

| Data | Source | Used for |
| --- | --- | --- |
| Bathymetry | GEBCO 2019 grid, 15 arc-second (GEBCO Compilation Group, 2019) | Whole domain |
| Nearshore bathymetry | Brazilian Navy nautical charts (from Quetzalcóatl et al., 2019) | Central Santa Catarina, depths under 50 m |
| Topography | Santa Catarina State digital terrain model, 2010 aerial survey (SDS, 2010) | Santa Catarina Island |
| Coastline | GSHHG shoreline database (Wessel and Smith, 1996) | Shoreline |

The script looks for these files in `datasets/MESH_BUILDING/BRASIL2/` inside the OceanMesh2D folder:

| File | Contents |
| --- | --- |
| `gebco_2019_brasil.nc` | GEBCO bathymetry |
| `topobathy8_geo.nc` | Nautical chart bathymetry for Santa Catarina. The script also reads land elevations from this file |
| `coastline03042020` | Shoreline (shapefile) |
| `overland03072020` | Inland limit of the mesh, at about 10 m elevation (shapefile) |
| `BRChannels_geo.shp` | Channel center lines |
| `Bboxes/bbox_sc.shp` | Five domain polygons, in this order: Florianopolis, Regional, Santa Catarina, Continental, Ingleses |

## Running the script

1. Install OceanMesh2D and put the input files in the folder above.
2. Set `om2d_dir` at the top of the script to your OceanMesh2D folder.
3. Run it one section at a time. In section 7 you pick the ocean and land boundary nodes by hand.

## Citation

If you use this mesh, please cite the paper:

> de Lima, A. d. S., Khalid, A., Miesse, T. W., Cassalho, F., Ferreira, C., Scherer, M. E. G., Bonetti, J. (2020). Hydrodynamic and Waves Response during Storm Surges on the Southern Brazilian Coast: A Hindcast Study. *Water*, 12(12), 3538. https://doi.org/10.3390/w12123538

## References

- GEBCO Compilation Group (2019). General Bathymetric Chart of the Oceans. British Oceanographic Data Centre, Liverpool, UK.
- Quetzalcóatl, O., González, M., et al. (2019). SMCε, a coastal modeling system for assessing beach processes and coastal interventions. *Environ. Model. Softw.*, 116, 131-152. https://doi.org/10.1016/j.envsoft.2019.03.001
- Roberts, K. J., Pringle, W. J., Westerink, J. J. (2019). OceanMesh2D 1.0: MATLAB-based software for two-dimensional unstructured mesh generation in coastal ocean modeling. *Geosci. Model Dev.*, 12, 1847-1868. https://doi.org/10.5194/gmd-12-1847-2019
- Secretaria de Estado do Desenvolvimento Econômico Sustentável (SDS) (2010). Levantamento Aerofotogramétrico 2010 - Modelo Digital de Terreno. Santa Catarina, Brazil.
- Wessel, P., Smith, W. H. F. (1996). A global, self-consistent, hierarchical, high-resolution shoreline database. *J. Geophys. Res. Solid Earth*, 101, 8741-8743. https://doi.org/10.1029/96JB00104
