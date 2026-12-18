%% Southern Brazil ADCIRC+SWAN mesh
%
% Builds the unstructured mesh used in:
%   de Lima, A. d. S., Khalid, A., Miesse, T. W., Cassalho, F., Ferreira, C.,
%   Scherer, M. E. G., Bonetti, J. (2020). Hydrodynamic and Waves Response
%   during Storm Surges on the Southern Brazilian Coast: A Hindcast Study.
%   Water, 12(12), 3538. https://doi.org/10.3390/w12123538
%
% Requires OceanMesh2D V2.5.0 (https://github.com/CHLNDDEV/OceanMesh2D) and
% the Mapping Toolbox (shaperead). See README.md for the input data.
%
% Run it one section at a time: step 7 needs you to pick nodes by hand.

clearvars; close all; clc;

%% 1. Paths

om2d_dir = 'C:/your/directory/OceanMesh2D';        % OceanMesh2D folder

cd(om2d_dir);
addpath(genpath('utilities/'));
addpath(genpath('datasets/'));
addpath(genpath('m_map/'));

data_dir  = 'datasets/MESH_BUILDING/BRASIL2/';
coastline = [data_dir 'coastline03042020'];        % shoreline
overland  = [data_dir 'overland03072020'];         % approx. 10 m elevation contour
gebco     = [data_dir 'gebco_2019_brasil.nc'];     % offshore bathymetry
topobathy = [data_dir 'topobathy8_geo.nc'];        % Santa Catarina nautical charts, plus land elevations

%% 2. Mesh size parameters (sizes in meters)

wl    = 100;               % elements per M2 wavelength
fs    = 4;                 % elements per width of shoreline features
dt    = 2;                 % time step the mesh must be stable for (s)
ch    = 0.1;               % resolution proportional to depth near channels
grade = [0.25 0 -inf       % gradation below the waterline
         0.1 inf 0];       % gradation overland
itmax = 80;                % mesh generation iterations

%% 3. Domain polygons and channel lines

to_xy = @(s) [s.X(:) s.Y(:)];

boxes    = shaperead([data_dir 'Bboxes/bbox_sc.shp']);
bbox     = arrayfun(to_xy, boxes(:)', 'UniformOutput', false);

lines    = shaperead([data_dir 'BRChannels_geo.shp']);
channels = arrayfun(to_xy, lines(:)', 'UniformOutput', false);

% Position of each domain in bbox_sc.shp
FLORIANOPOLIS = 1; REGIONAL = 2; SANTA_CATARINA = 3; CONTINENTAL = 4; INGLESES = 5;

%% 4. Underwater domains, from coarse to fine

% Continental: 20-50 km
gdat_con = geodata('shp',coastline, 'dem',gebco, 'h0',20e3, 'bbox',bbox{CONTINENTAL});
fh_con   = edgefx('geodata',gdat_con, 'fs',fs, 'wl',wl, ...
                  'max_el',50e3, 'dt',dt, 'g',grade);

% Regional: 1.8-8 km
gdat_reg = geodata('shp',coastline, 'dem',gebco, 'h0',1800, 'bbox',bbox{REGIONAL});
fh_reg   = edgefx('geodata',gdat_reg, 'fs',fs, 'max_el_ns',1500, 'wl',wl, ...
                  'max_el',8e3, 'dt',dt, 'g',grade);

% Santa Catarina: 600-1800 m
gdat_sc  = geodata('shp',coastline, 'dem',topobathy, 'h0',600, 'bbox',bbox{SANTA_CATARINA});
fh_sc    = edgefx('geodata',gdat_sc, 'fs',fs, 'max_el_ns',300, 'wl',wl, ...
                  'max_el',1800, 'dt',dt, 'g',grade);

% Florianopolis: 150-800 m, refined along the channels (thalwegs).
% The minimum channel size and reslope angle are left at the OceanMesh2D
% defaults (100 m and 60 degrees), as in the original run.
gdat_fl  = geodata('shp',coastline, 'dem',topobathy, 'h0',150, 'bbox',bbox{FLORIANOPOLIS});
fh_fl    = edgefx('geodata',gdat_fl, 'fs',fs, 'ch',ch, 'Channels',channels, ...
                  'max_el_ns',350, 'wl',wl, 'max_el',800, 'dt',dt, 'g',grade);

% Ingleses: 20-100 m
gdat_ing = geodata('shp',coastline, 'dem',topobathy, 'h0',20, 'bbox',bbox{INGLESES});
fh_ing   = edgefx('geodata',gdat_ing, 'fs',fs, 'max_el_ns',80, 'wl',wl, ...
                  'max_el',100, 'dt',dt, 'g',grade);

% Check the coastline and depths of each domain
for g = {gdat_con, gdat_reg, gdat_sc, gdat_fl, gdat_ing}
    figure; plot(g{1},'shp');
    figure; plot(g{1},'dem');
end

%% 5. Build the mesh in two passes

edge_functions = {fh_con fh_reg fh_sc fh_fl fh_ing};

% First pass: underwater only, to lock the shoreline in place
opts = meshgen('ef',edge_functions, ...
               'bou',{gdat_con gdat_reg gdat_sc gdat_fl gdat_ing}, ...
               'plot_on',1, 'proj','lambert', 'itmax',itmax);
opts = opts.build;

m_water = opts.grd;
m_water = makens(m_water,'auto',gdat_con);         % shoreline constraints only
[pfix,egfix] = extractFixedConstraints(m_water);
write(m_water,'Brasil_coarse');

% Second pass: Florianopolis and Ingleses extended over land
gdat_fl_land  = geodata('shp',overland, 'dem',topobathy, 'h0',600, 'bbox',bbox{FLORIANOPOLIS});
gdat_ing_land = geodata('shp',overland, 'dem',topobathy, 'h0',20,  'bbox',bbox{INGLESES});

for g = {gdat_fl_land, gdat_ing_land}
    figure; plot(g{1},'shp');
    figure; plot(g{1},'dem');
end

opts = meshgen('ef',edge_functions, ...
               'bou',{gdat_con gdat_reg gdat_sc gdat_fl_land gdat_ing_land}, ...
               'plot_on',1, 'proj','lambert', ...
               'pfix',pfix, 'egfix',egfix, 'itmax',itmax);
opts = opts.build;

m = opts.grd;
write(m,'BrasilV2');

%% 6. Depths and time step

% Coarse to fine, so better data replaces GEBCO. Depths are positive down:
% at least 1 m in water, and land up to 900 m high.
m = interp(m, gdat_con, 'nan','fill', 'mindepth',1);
m = interp(m, gdat_reg, 'mindepth',1);
m = interp(m, gdat_sc,  'mindepth',1);
m = interp(m, gdat_fl,  'mindepth',1);
m = interp(m, gdat_fl_land, 'mindepth',-900);
write(m,'BrasilV2_Ov');
plot(m,'bmesh');

m = CheckTimestep(m,dt);                           % also removes the boundaries
write(m,'BrasilV2_Ov_dt');

%% 7. Boundaries (interactive)

m = makens(m,'islands',gdat_con);
m = makens(m,'outer',0);    % pick the end nodes of the open ocean boundary: type 2 (elevation)
m = makens(m,'outer',1);    % pick the same nodes for the land boundary: type 1 (flux), then 20

plot(m,'bd',0);
write(m,'BrasilV2_final');
