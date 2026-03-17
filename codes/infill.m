%% subroutine to fill up spaces without ray coverage & plot it
load('/Users/asifashraf/Documents/code_repo/plotStingrayInversion/outputs/temp/slab_model_trim.mat');
model = subMoho_model_trim;
srModel_trim_inFill = model;


% Define sizes
[sizeX, sizeY, sizeZ] = size(srModel_trim_inFill);

% Define chunk sizes (adjust based on your RAM)
chunkX = 200; 
chunkY = 200; 
chunkZ = 200;

% Define the overlap/padding size
% 10 pixels is usually plenty to prevent visible seams
pad = 20; 

% Pre-allocate a waitbar to track this massive operation
h = waitbar(0, 'Processing 3D Chunks...');
total_chunks = ceil(sizeX/chunkX) * ceil(sizeY/chunkY) * ceil(sizeZ/chunkZ);
current_chunk = 0;

% Iterate through the matrix block by block
for x = 1:chunkX:sizeX
    for y = 1:chunkY:sizeY
        for z = 1:chunkZ:sizeZ
            current_chunk = current_chunk + 1;
            
            % 1. Define boundaries for the CORE block
            x_start = x;  x_end = min(x + chunkX - 1, sizeX);
            y_start = y;  y_end = min(y + chunkY - 1, sizeY);
            z_start = z;  z_end = min(z + chunkZ - 1, sizeZ);
            
            % Extract the core block to check if we even need to process it
            core_block = srModel_trim_inFill(x_start:x_end, y_start:y_end, z_start:z_end);
            nan_mask = isnan(core_block);
            
            % Only spend time running inpaintn if the core actually contains NaNs
            if any(nan_mask(:))
                
                % 2. Define boundaries for the PADDED block
                % We use max() and min() so we don't ask for index 0 or index 1001
                x_pad_start = max(1, x_start - pad); x_pad_end = min(sizeX, x_end + pad);
                y_pad_start = max(1, y_start - pad); y_pad_end = min(sizeY, y_end + pad);
                z_pad_start = max(1, z_start - pad); z_pad_end = min(sizeZ, z_end + pad);
                
                % Extract the padded chunk
                padded_chunk = srModel_trim_inFill(x_pad_start:x_pad_end, y_pad_start:y_pad_end, z_pad_start:z_pad_end);
                
                % 3. Run inpaintn on the padded chunk
                % 50-100 iterations is a good balance. 
                padded_filled = inpaintn(padded_chunk, 70);
                
                % 4. Calculate where our core sits INSIDE the padded chunk
                core_idx_X = (x_start - x_pad_start + 1) : (x_end - x_pad_start + 1);
                core_idx_Y = (y_start - y_pad_start + 1) : (y_end - y_pad_start + 1);
                core_idx_Z = (z_start - z_pad_start + 1) : (z_end - z_pad_start + 1);
                
                % Extract the filled core from the padded result
                core_filled = padded_filled(core_idx_X, core_idx_Y, core_idx_Z);
                
                % Carefully update ONLY the NaN values in the original matrix
                % This prevents the smoothing algorithm from altering your valid data
                core_block(nan_mask) = core_filled(nan_mask);
                srModel_trim_inFill(x_start:x_end, y_start:y_end, z_start:z_end) = core_block;
                
            end
            
            % Update the waitbar
            waitbar(current_chunk / total_chunks, h);
        end
    end
end

close(h);
disp('3D Interpolation Complete.');



figure(1), clf

for i = 1:length(model(1,1,:))

figure(1), clf
contourf((squeeze(model(:,:,i)))', [1.5:.5:8.1])
caxis([1.5 8.1])
colormap(flip(jet))
colorbar
title(string(i))
saveas(gcf, append('/Users/asifashraf/Documents/Manuscripts/UO_tomography3/figures/notFilled/', string(i), '.png'))

end


figure(1), clf

for i = 1:length(srModel_trim_inFill(1,1,:))

figure(1), clf
contourf((squeeze(srModel_trim_inFill(:,:,i)))', [1.5:.5:8.1])
caxis([1.5 8.1])
colormap(flip(jet))
colorbar
title(string(i))
saveas(gcf, append('/Users/asifashraf/Documents/Manuscripts/UO_tomography3/figures/inFilled/', string(i), '.png'))

end
