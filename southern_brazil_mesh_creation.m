%%

cd 'E:\MODEL_TESTS\OCEANMESH2D\OceanMesh2D'

clearvars; clc; close all; clear all;

addpath(genpath('utilities/'))
addpath(genpath('datasets/'))
addpath(genpath('m_map/'))

%% STEP 1: set parameters for mesh.

grade     = 0.35;               % mesh grade in decimal percent.
wl        = 100;                 % 60 elements resolve M2 wavelength.
dt        = 2;                  % Automatically set timestep based on nearshore res
fs        = 4 ;                 % Place 3 vertices per width of shoreline feature. (was 3)

angleOfReslope    = 60 ;            % Control width of channel by changing angle of reslope.
grade             = [0.25 0 -inf    % Use a spatially variable gradation rate overland.
                         0.1 inf 0] ;             
ch = 0.1 ;                          % Scale resolution propotional to depth nearby thalweg.

%% Domain

domain = shaperead('datasets/MESH_BUILDING/BRASIL2/Bboxes/bbox_sc.shp');
test{1,length(domain)} = 0;
for ii=1:length(domain)
    temp2 = table2array(table(reshape(domain(ii).X,[length(domain(ii).X),1]),reshape(domain(ii).Y,[length(domain(ii).Y),1])));
    test{1,ii} = temp2;
end

%% Channels

channel = shaperead('datasets/MESH_BUILDING/BRASIL2/BRChannels_geo.shp');
s_test{1,length(channel)} = 0;
for i=1:length(channel)
    temp = table2array(table(reshape(channel(i).X,[length(channel(i).X),1]),reshape(channel(i).Y,[length(channel(i).Y),1])));
    s_test{1,i} = temp;
end

%% Underwater Continental

min_el    = 20e3;  		        % Minimum mesh resolution in meters. (was 5e3)
max_el    = 50e3                % Maximum mesh resolution in meters. (was 20e3)

coastline = 'datasets/MESH_BUILDING/BRASIL2/coastline03042020';
demfile   = 'datasets/MESH_BUILDING/BRASIL2/gebco_2019_brasil.nc';

gdatcon = geodata('shp',coastline,...
                 'dem',demfile,...
                 'h0',min_el,...
                 'bbox',test{1,4}); %4
             
fhcon = edgefx('geodata',gdatcon,...
             'fs',fs,...
             'wl',wl,...
             'max_el',max_el,...
             'dt',dt,...
             'g',grade); 
         
%Test the areas of interest
figure;plot(gdatcon,'shp');          
figure;plot(gdatcon,'dem'); 

%% delete start

mshopts = meshgen('ef',{fhcon fhreg},'bou',{gdatcon gdatreg},'plot_on',1,'proj','lambert','itmax',30);
% now build the mesh with your options and the edge function.
mshopts = mshopts.build;
m = mshopts.grd ;
% plot(m,'tri')
write(m,'delete'); % FINAL PART, SAVE MESH AND CHECK ON SMS

% delete end

%% Underwater Regional

min_el    = 1800;  		    % minimum resolution in meters. (was 1e3)
max_el    = 8e3; 		    % maximum resolution in meters. (was 8e3)
max_el_ns = 1500;  		    % maximum resolution nearshore. (was 1e3)

coastline = 'datasets/MESH_BUILDING/BRASIL2/coastline03042020';
demfile   = 'datasets/MESH_BUILDING/BRASIL2/gebco_2019_brasil.nc';

gdatreg = geodata('shp',coastline,...
                 'dem',demfile,...
                 'h0',min_el,...
                 'bbox',test{1,2});
             
fhreg = edgefx('geodata',gdatreg,...
             'fs',fs,...
             'max_el_ns',max_el_ns,...
             'wl',wl,...
             'max_el',max_el,...
             'dt',dt,...
             'g',grade); 
         
%Test the areas of interest
figure;plot(gdatreg,'shp');          
figure;plot(gdatreg,'dem');           

%% Underwater Santa Catarina

min_el    = 600;  		    % minimum resolution in meters. (was 1e3)
max_el    = 1800; 		    % maximum resolution in meters. (was 5e3)
max_el_ns = 300;  		    % maximum resolution nearshore. (was 1e3)

coastline = 'datasets/MESH_BUILDING/BRASIL2/coastline03042020';
demfile   = 'datasets/MESH_BUILDING/BRASIL2/topobathy8_geo.nc';

gdatsc = geodata('shp',coastline,...
                 'dem',demfile,...
                 'h0',min_el,...
                 'bbox',test{1,3});
             
fhsc = edgefx('geodata',gdatsc,...
             'fs',fs,...
             'max_el_ns',max_el_ns,...
             'wl',wl,...
             'max_el',max_el,...
             'dt',dt,...
             'g',grade);   
         
%Test the areas of interest
figure;plot(gdatsc,'shp');          
figure;plot(gdatsc,'dem');           

%% Underwater Florianopolis

min_el    = 150;  		    % minimum resolution in meters. (was 40, 80)
min_el_ch = 350;            % to bound the minimum resolution in channel (was 100, 200)
max_el    = 800; 		    % maximum resolution in meters. (was 500, 750)
max_el_ns = 350;  		            % maximum resolution nearshore. (was 100, 200)

coastline = 'datasets/MESH_BUILDING/BRASIL2/coastline03042020';
demfile   = 'datasets/MESH_BUILDING/BRASIL2/topobathy8_geo.nc';

%polygon boubox
gdatfl = geodata('shp',coastline,...
                 'dem',demfile,...
                 'h0',min_el,...
                 'bbox',test{1,1});
      
fhfl = edgefx('geodata',gdatfl,...
             'fs',fs,...
             'ch',0.1,...
             'Channels',s_test,...
             'max_el_ns',max_el_ns,...
             'wl',wl,...
             'max_el',max_el,...
             'dt',dt,...
             'g',grade);   
         
%Test the areas of interest
figure;plot(gdatfl,'shp');          
figure;plot(gdatfl,'dem');

%% Underwater Ingleses

min_el    = 20;  		    % minimum resolution in meters. (was 40, 80)
max_el    = 100; 		    % maximum resolution in meters. (was 500, 750)
max_el_ns = 80;  		            % maximum resolution nearshore. (was 100, 200)

coastline = 'datasets/MESH_BUILDING/BRASIL2/coastline03042020';
demfile   = 'datasets/MESH_BUILDING/BRASIL2/topobathy8_geo.nc';

%polygon boubox
gdating = geodata('shp',coastline,...
                 'dem',demfile,...
                 'h0',min_el,...
                 'bbox',test{1,5});
      
fhing = edgefx('geodata',gdating,...
             'fs',fs,...
             'max_el_ns',max_el_ns,...
             'wl',wl,...
             'max_el',max_el,...
             'dt',dt,...
             'g',grade);   
         
%Test the areas of interest
figure;plot(gdating,'shp');          
figure;plot(gdating,'dem');
         
%% Build the mesh   

% mshopts = meshgen('ef',fhcon,'bou',gdatcon,'plot_on',1,'proj','lambert','itmax',40);
         
mshopts = meshgen('ef',{fhcon fhreg fhsc fhfl fhing},'bou',{gdatcon gdatreg gdatsc gdatfl gdating},'plot_on',1,'proj','lambert','itmax',80);

mshopts = mshopts.build;

%% Get fixed constraints and update gdat with overland meshing domain.

muw = mshopts.grd ;
muw = makens(muw,'auto',gdatcon) ; % apply so that extractFixedConstraints only grabs the shoreline constraints.

[pfix,egfix] = extractFixedConstraints(muw) ;

write(muw,'Brasil_coarse');

%% Overland areas for Florianopolis

min_el    = 600;  		        % Minimum mesh resolution in meters. (was 100)
max_el    = [75e3 0 -inf        % Globally, maximum mesh resolution in meters.
             1000 inf 0];        % Overland, maximum mesh resolution in meters.

% New coastline based on aprox. 10m elevation contour.

coastlineov = 'datasets/MESH_BUILDING/BRASIL2/overland03072020';
demfileov   = 'datasets/MESH_BUILDING/BRASIL2/topobathy8_geo.nc';

gdatov = geodata('shp',coastlineov,...
               'dem',demfileov,...
               'bbox',test{1,1},...
               'h0',min_el);
           
%Test the areas of interest
figure;plot(gdatov,'shp');          
figure;plot(gdatov,'dem');

%% Overland areas for Ingleses

min_el    = 20;  		    % minimum resolution in meters. (was 40, 80)
max_el    = 100; 		    % maximum resolution in meters. (was 500, 750)
max_el_ns = 80;  		            % maximum resolution nearshore. (was 100, 200)

coastlineov = 'datasets/MESH_BUILDING/BRASIL2/overland03072020';
demfileov   = 'datasets/MESH_BUILDING/BRASIL2/topobathy8_geo.nc';

%polygon boubox
gdatov2 = geodata('shp',coastlineov,...
                 'dem',demfileov,...
                 'h0',min_el,...
                 'bbox',test{1,5});

%Test the areas of interest
figure;plot(gdatov2,'shp');          
figure;plot(gdatov2,'dem');


%% Build the mesh again

mshopts_ov = meshgen('ef',{fhcon fhreg fhsc fhfl fhing},'bou',{gdatcon gdatreg gdatsc gdatov gdatov2},'plot_on',1,'proj','lambert',...
                  'pfix',pfix,'egfix',egfix,'itmax',80);

mshopts_ov = mshopts_ov.build;

mov = mshopts_ov.grd ;

write(mov,'BrasilV2');


%% Interpolate Topo/Bathy

m1 = interp(mov,gdatcon,'nan','fill','mindepth',1); % interpolate bathy to the 
m2 = interp(m1,gdatreg,'mindepth',1); % interpolate bathy to the 
m3 = interp(m2,gdatsc,'mindepth',1); % interpolate bathy to the 
m4 = interp(m3,gdatfl,'mindepth',1); % interpolate bathy to the 
m5 = interp(m4,gdatov,'mindepth',-900); % interpolate bathy to the 

write(m5,'BrasilV2_Ov');

plot(m5,'bmesh')

m6 = m5;

m7 = CheckTimestep(m6,dt); 

write(m7,'BrasilV2_Ov_dt');


%% Create boundaries 

m8 = makens(m7,'islands',gdatcon);
% m5 = makens(m4,'auto',gdatreg);

%Make the boudaries separately
m9 = makens(m8,'outer',0); % make the outer boundary,select land nodes clockwise (6024.3945) and do "2" elevation
m10 = makens(m9,'outer',1); % make the outer boundary,select land nodes clockwise (6024.3945) and do "1" and "20" islands

plot(m10,'bd',0) %plot final boundaries

write(m10,'BrasilV2_final');

%% If necessary create no adv for the mesh




