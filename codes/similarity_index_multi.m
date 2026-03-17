% to perform similarity index for multiple shapefiles/polygons

% use the slab to nan values below the slab

% make slab from moho
slab = inv.srModel.interface(1).elevation + 6;

% put nans below slab
Vp_woSlab = [];
for i = 1:length(dp_hang_array)
    
    dp = dp_hang_array(i);
    vp_xy = squeeze(model_hanged(:,:,i));
    
    vp_xy(find(slab>dp)) = nan;

    Vp_woSlab(:,:,i) = vp_xy;
end

% use dws to make the 3-D Vp model invisible where I don't have data
dws_modelSpace(dws_modelSpace<dws_lwBound) = NaN;
Vp_woSlab(isnan(dws_modelSpace)) = NaN;

s_total = input('Number of polygons? ');

% --- Input Loop: User inputs file info and type ---
clear sst; % sst = shapefile structure
for i = 1:s_total
    disp(['--- Polygon ', num2str(i), '/', num2str(s_total), ' ---']);
    
    % 1. Ask for the type of file
    valid_type = false;
    while ~valid_type
        type_in = input('   File Type? (1 = Shapefile, 2 = ASCII [Lon Lat]): ');
        if type_in == 1 || type_in == 2
            sst(i).type = type_in;
            valid_type = true;
        else
            disp('   Invalid input. Please enter 1 or 2.');
        end
    end

    % 2. Ask for directory and name
    sst(i).direc = input(append('   Enter file directory/path: '));
    sst(i).name  = input('   Name for output file: ');
end

% --- Calculation Loop ---
for i = 1:s_total

    % Prepare variables to hold polygon coordinates regardless of source
    poly_lon = [];
    poly_lat = [];

    % Check file type and load data accordingly
    if sst(i).type == 1
        % --- SHAPEFILE CASE ---
        S = shaperead(sst(i).direc);
        
        % If shaperead returns multiple structures, we assume we use the first 
        % or concatenate. Here we stick to the original logic (assuming single structure).
        % Extracting X (Lon) and Y (Lat)
        if length(S) > 1
             % Concatenate if multiple shapes exist in one file
             poly_lon = [S.X];
             poly_lat = [S.Y];
        else
             poly_lon = S.X;
             poly_lat = S.Y;
        end

    elseif sst(i).type == 2
        % --- ASCII CASE ---
        % Format: Lon in Col 1, Lat in Col 2
        raw_data = load(sst(i).direc); % Assumes space/tab delimited
        
        poly_lon = raw_data(:, 1);
        poly_lat = raw_data(:, 2);
        
        % Ensure polygon is closed for inpolygon (append first point to end if necessary)
        if (poly_lon(1) ~= poly_lon(end)) || (poly_lat(1) ~= poly_lat(end))
            poly_lon(end+1) = poly_lon(1);
            poly_lat(end+1) = poly_lat(1);
        end
    end

    % --- Common Processing (Using poly_lon/poly_lat) ---

    % find regions within the boundary of shapefile/polygon
    [lon_grid_s, lat_grid_s] = meshgrid(min(poly_lon):0.1:max(poly_lon),...
                                        min(poly_lat):0.1:max(poly_lat));
                                    
    lon_grid_s_flat  = lon_grid_s(:); lat_grid_s_flat = lat_grid_s(:);
    
    inside_shapefile = inpolygon(lon_grid_s_flat, lat_grid_s_flat, poly_lon, poly_lat);
    
    shapefile_lon = lon_grid_s_flat(inside_shapefile);
    shapefile_lat = lat_grid_s_flat(inside_shapefile);

    figure(1), clf
    plot(lon_grid_s, lat_grid_s, '.r')
    hold on
    plot(shapefile_lon, shapefile_lat, '.y')
    % Optional: visualize the boundary line to confirm correct load
    plot(poly_lon, poly_lat, 'k-', 'LineWidth', 2); 

    disp(append('Avg V calc for polygon-(', string(i),'/', string(s_total),')'))
    
    % average Vp at each depth
    avg_vp_dp_s = []; std_vp_dp_s = [];
    for j = 1:dp_intv_SI:length(dp_hang_array)
    
        disp(append('    dp (', string(j), '/', string(length(dp_hang_array)), ')'))
    
        vp_xy = squeeze(Vp_woSlab(:,:,j));

        vp_s  = griddata(inv.srModel.LON, inv.srModel.LAT, vp_xy, shapefile_lon, shapefile_lat);
    
        vp_s(isnan(vp_s)) = []; s_mean = mean(vp_s); s_std = std(vp_s);
    
        avg_vp_dp_s = vertcat(avg_vp_dp_s, s_mean);
        std_vp_dp_s = vertcat(std_vp_dp_s, s_std);
    
    end

    % depth array corresponding to the Vp profile
    dp_sm = dp_hang_array(1:dp_intv_SI:end);

    % write the avg Vp profile
    fileID = fopen(append(outDir_plot_smInd, 'avg_Vp_', sst(i).name, '.txt'), 'w');
    fprintf(fileID, '%12.5s %12.5s %12.5s\n', 'Dp', 'Vp', 'STD');
    for j = 1:length(dp_sm)
        fprintf(fileID, '%12.5f %12.5f %12.5f\n', dp_sm(j), avg_vp_dp_s(j), std_vp_dp_s(j))
    end
    fclose(fileID);

end