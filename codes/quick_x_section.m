%  Script to quickly plot TomoLab model crossSection
%  Asif

clear all, close all, clc

%% ----------- INPUT --------------

% directory of talapas folder in pc
talapas_dir_home     = '/Users/asifashraf/Talapas/';

% directory of talapas input folder in cluster
talapas_dir_cluster  = '/gpfs/projects/proteus/aashraf/srInput/';

% name of the folder that has downloaded inversion result
inv_folder_name      = '260305_214151';

% iteration no desired 
iteration_no         = 7;

% resolution in three directions (number of points)
x_res = 1000 ; y_res = 1000 ; z_res = 1000 ;

% all possible directories that have stingray structures
addpath '/Users/asifashraf/Talapas/srInput';
addpath '/Users/asifashraf/Documents/MATLAB/Cascadia Analysis/Stingray_structures/';
addpath '/Users/asifashraf/Documents/MATLAB/Cascadia Analysis/Initial_Model/New_models_output/';


%% ----------- Auto Load --------------

%inversion folder
glob_dir   = append(talapas_dir_home, 'tlOutput/', inv_folder_name);
addpath (glob_dir)

%tlControl
theControl = append(glob_dir, '/tlControl.mat');
load(theControl)

%Starting model
theintModel= which(tlControl.files.Model((length(talapas_dir_cluster)+1):end));
%int        = load(theintModel);

%Inverse model
theinvModel= which(append('srModel_it', num2str(iteration_no), '.mat'));
%inv        = load('/Users/asifashraf/Talapas/srInput/srModel_28-Aug-2024_chk3_chck404040M0.2whole.mat');
inv       = load(theinvModel);
%inv        = load('/Users/asifashraf/Documents/MATLAB/srModel_accPrsm.mat');

%tlPert
thePert    = (append(talapas_dir_home, 'tlOutput/', inv_folder_name, '/tlPert_it', num2str(iteration_no), '.mat'));
load(thePert)

%tlArrival
theArrival = which(tlControl.files.Arrival((length(talapas_dir_cluster)+1):end));
load(theArrival);

%tlMisfit
theMisfit = which(append('tlMisfit_it', num2str(iteration_no), '.mat'));
load(theMisfit)

%srStation
theStation = which(tlControl.files.Station((length(talapas_dir_cluster)+1):end));
load(theStation);

%srEvent
theEvent   = which(tlControl.files.Event((length(talapas_dir_cluster)+1):end));
load(theEvent);

%srGeometry
theGeometry= which(tlControl.files.Geometry((length(talapas_dir_cluster)+1):end));
load(theGeometry);

tlControl.files
tlMisfit

%% ------------ Plotting -------------

figure(1), clf
plot(inv.srModel.LON, inv.srModel.LAT, '.y')
hold on
plot(srStation.longitude, srStation.latitude, 'vr')
plot(srEvent.longitude, srEvent.latitude, '.r')

inpDir_shapefiles = '/Users/asifashraf/Documents/code_repo/plotStingrayInversion/inputs/shapefiles/';
run('/Users/asifashraf/Documents/code_repo/plotStingrayInversion/codes/load_shapefiles.m')
run('/Users/asifashraf/Documents/code_repo/plotStingrayInversion/codes/plot_shapefiles.m')

xlim([min(inv.srModel.LON(:))-.5 max(inv.srModel.LON(:))+.5])
ylim([min(inv.srModel.LAT(:))-.5 max(inv.srModel.LAT(:))+.5])

% either choose two points from map/specify lat-lon of two points
figure(1)
title('Choose two points')
[x_lon, y_lat] = ginput(2);

%{
x_lon = [-126.3726 -123.1715];
y_lat = [43.2391 43.7387];
%}

hold on
plot(x_lon, y_lat, '-k')
[x, y] = map2xy(x_lon, y_lat, srGeometry);

disp('working on plotting ...')


zm = inv.srModel.zg;

xline = linspace(x(1),x(2),x_res);
yline = linspace(y(1),y(2),y_res);
% 
xline_lon = linspace(x_lon(1),x_lon(2),x_res);
yline_lon = linspace(y_lat(1),y_lat(2),x_res);



ucross = zeros(z_res,inv.srModel.nz);

% get DWS in 3-D space
[PertX, PertY, PertZ]    = meshgrid(tlPert.U.P.y, tlPert.U.P.x, tlPert.U.P.z);
[ModelX, ModelY, ModelZ] = meshgrid(inv.srModel.yg, inv.srModel.xg, inv.srModel.zg);
[ModelXZ, ModelZX]       = meshgrid(inv.srModel.xg, inv.srModel.zg);
[ModelXY, ModelYX]       = meshgrid(inv.srModel.xg, inv.srModel.yg);
dws_modelSpace           = interp3(PertX, PertY, PertZ, tlPert.U.P.dws, ModelX, ModelY, ModelZ);

for iz = 1:inv.srModel.nz

    zline           = ones(size(xline))*zm(iz);    
    [uout]          = interp3(inv.srModel.yg,inv.srModel.xg,inv.srModel.zg,inv.srModel.P.u,...
                                yline,xline,zline);   
    %[uout_int]      = interp3(int.srModel.yg,int.srModel.xg,int.srModel.zg,int.srModel.P.u,...
                                %yline,xline,zline); 
    [elevout]       = interp2(inv.srModel.yg,inv.srModel.xg,inv.srModel.elevation,yline,xline);
    [interface_out] = interp2(inv.srModel.yg,inv.srModel.xg,inv.srModel.interface(1).elevation,yline,xline);
    [dws_out]       = interp3(inv.srModel.yg,inv.srModel.xg,inv.srModel.zg,dws_modelSpace,yline,xline,zline);

    ucross(:,iz)    = uout;
    %ucross_int(:,iz)= uout_int;
    basement(:,iz)  = interface_out;
    dws(:,iz)       = dws_out;
end

% use dws on ucross
clear ucross_masked
clear ucross_int_masked
for i = 1:width(dws)
    dws_2D    = dws(:,i);
    uX_2D     = ucross(:,i);
    %uX_int_2D = ucross_int(:,i);

    noHit_ind = (dws_2D<0.001);
    uX_2D(noHit_ind)   = nan;
    uX_int_2D(noHit_ind) = nan;

    ucross_masked(:,i) = uX_2D;
    %ucross_int_masked(:,i) = uX_int_2D;
end

maxelevout = max(elevout)+max(zm);
minelevout = min(elevout)+min(zm);
zg         = linspace(minelevout,maxelevout,z_res)';


% hang from topography
uu = zeros(x_res,z_res);
for iu = 1:x_res

    u2interp = ucross_masked(iu,:)';
    u2interp_woMask = ucross(iu,:)';

    %u2interp_int = ucross_int_masked(iu,:)';
    %u2interp_int_woMask = ucross_int(iu,:)';

    dws_A = dws(iu,:)';

    z2interp = zm+elevout(iu);
    zout     = zg;
    
    uout        = interp1(z2interp, u2interp, zout);
    uout_woMask = interp1(z2interp, u2interp_woMask, zout);

    %uout_int    = interp1(z2interp, u2interp_int, zout);
    %uout_int_womask = interp1(z2interp, u2interp_int_woMask, zout);

    dws_interp  = interp1(z2interp, dws_A, zout);

    uu(iu,:)  = uout';
    %u_int(iu,:) = uout_int';

    u_woMask(iu,:) = uout_woMask';
    %u_int_woMask(iu,:) = uout_int_womask';

    dws_B(iu,:) = dws_interp;

end


[lon_, lat_] = xy2map(xline, yline, srGeometry);
[Y,X] = meshgrid(zg, lon_);

[yLineG, xlineG] = meshgrid(zg, xline);


%% ----------- Figures -------------

fg = figure(809); clf
fg.Position = [10 10 900 400];
contourf(X,Y,(1./uu), [1.5:.25:8.1], 'LineStyle', 'none')

colormap(flip(jet(13)))
caxis([1.5 8.1])
colorbar

set(gca, 'FontSize', 16)
ylim([-40 2])
hold on
plot(lon_, elevout, '-k', 'LineWidth', 2)

title(append('First Point: ', string(x_lon(1)), ' || ', string(y_lat(1)), ...
                    ' ~~ Second Point: ', string(x_lon(2)), ' || ', string(y_lat(2))))

exportgraphics(fg, '/Users/asifashraf/Documents/Manuscripts/UO_tomography3/figures/x-sections/8.png', 'Resolution', 300);

f = figure(8099); clf
f.Position = [10 10 900 400];
contourf(X,Y,1./u_woMask, [1.5:.25:8.1], 'LineStyle', 'none')

colormap(flip(jet(13)))
caxis([1.5 8.1])
colorbar

set(gca, 'FontSize', 16)
ylim([-40 2])
hold on
plot(lon_, elevout, '-k', 'LineWidth', 2)
title('Inverted Model without mask')

















