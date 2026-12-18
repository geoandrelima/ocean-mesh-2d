# Southern Brazil ADCIRC mesh

Final mesh files and MATLAB script for the unstructured ADCIRC+SWAN mesh of the southern Brazilian coast, with high resolution around Santa Catarina Island. It uses the [OceanMesh2D](https://github.com/CHLNDDEV/OceanMesh2D) toolbox and supports this study:

> de Lima, A. d. S., Khalid, A., Miesse, T. W., Cassalho, F., Ferreira, C., Scherer, M. E. G., Bonetti, J. (2020). Hydrodynamic and Waves Response during Storm Surges on the Southern Brazilian Coast: A Hindcast Study. *Water*, 12(12), 3538. https://doi.org/10.3390/w12123538

## Mesh files

The final mesh from the paper is in [`mesh/`](mesh). To reproduce the simulations, use these files directly.

| File | Contents |
| --- | --- |
| [`mesh/fort.14`](mesh/fort.14) | ADCIRC grid: 116,695 nodes and 229,904 elements, with depths and boundaries (longitude and latitude in degrees, depths in meters, positive down) |
| [`mesh/fort.13`](mesh/fort.13) | Nodal attributes: Manning's n at the sea floor and primitive weighting in the continuity equation (tau0) |

The run control file (`fort.15`), the wind and pressure forcing, and the input data for the script are not included.

## What the script does

The script dates from January 2020 and builds mesh version `BrasilV19`, which was then edited by hand. It shows how the mesh was designed, but running it will not give exactly the files in `mesh/`.

`southern_brazil_mesh_creation.m` builds four nested domains, merges them into one mesh, adds an overland area, interpolates bathymetry and topography, and sets the boundaries.

| Domain | Minimum element size | Maximum element size |
| --- | --- | --- |
| Continental | 5 km | 50 km |
| Regional | 500 m | 25 km |
| Local | 100 m | 1 km |
| Micro (part of Santa Catarina Island, with overland area) | 20 m | 100 m |

The last section starts from the hand-edited mesh and writes a nodal attributes file (`fort.13`) with tau0 and advection settings. It does not create the Manning's n values found in `mesh/fort.13`.

## Requirements

- MATLAB
- [OceanMesh2D](https://github.com/CHLNDDEV/OceanMesh2D) and its `utilities`, `datasets` and `m_map` folders. The method is described in Roberts et al. (2019), *Geosci. Model Dev.*, 12, 1847-1868, https://doi.org/10.5194/gmd-12-1847-2019
- MATLAB's Mapping Toolbox, for `shaperead` in the `fort.13` section

### Input files

The script expects these inside the OceanMesh2D folder:

| File | Used for |
| --- | --- |
| `datasets/MESH_BUILDING/BRASIL/FINAL_LINES/GSHHS_f_L1_v3` | Coastline |
| `datasets/MESH_BUILDING/BRASIL/FINAL_LINES/GSHHS_f_L1_v3_OL` | Coastline for the overland area |
| `datasets/global_dem.nc` | Depths, continental domain |
| `datasets/MESH_BUILDING/BRASIL/CONTINENTAL/gebco_2019_brasil.nc` | Depths, regional domain |
| `datasets/MESH_BUILDING/BRASIL/LOCAL/BATIMETRIA/mer_LC_SMC_30m.nc` | Depths, local domain |
| `datasets/MESH_BUILDING/BRASIL/MICRO/natneiwgs.nc` | Depths and land elevation, micro domain |

The paper lists its sources as GEBCO, Brazilian Navy nautical charts, the Santa Catarina State (SDS) elevation model and the GSHHG coastline.

## Running it

1. Install OceanMesh2D and put the input files in the folders above.
2. Run the script from the OceanMesh2D folder, one section at a time. Setting the outer boundaries (`makens(..., 'outer', ...)`) needs you to choose nodes by hand.
3. Edit the resulting `BrasilV19` mesh as needed. The comments in the script note that the first island boundary, which covers the whole domain, has to be deleted manually.
4. For `fort.13`, change the two `E:\MODEL_TESTS\...` paths to your own edited mesh and advection polygon, then run the last section.
