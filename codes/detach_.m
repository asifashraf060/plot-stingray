%% subroutine to detach broad tectonic elements based on interface

load([outDir_plot_temp, 'srModel_trim.mat'])

% ---- define interface/layers to separate out model ----

% defining basement and moho in elevation from srModel interface
moho = inv.srModel.interface(1).elevation;
basement = moho + 6.5;

% ---- detach the model beneath Moho ----

nI = length(srModel_trim(:,1,1));   % total iterations of outer loop
h = waitbar(0,'Detaching model beneath Moho...');

subMoho_model = []; subMoho_depth = []; subMoho_depthdiff = [];
for i = 1:nI

    waitbar(i/nI, h, sprintf('Processing slice %d of %d', i, nI));

    for j = 1:length(srModel_trim(1,:,1))

        m_1D = squeeze(srModel_trim(i,j,:));
        i_1D = moho(i,j);

        dp_idx = find(abs(dp_arr_trim-i_1D) == min(abs(dp_arr_trim-i_1D)));

        L = numel(dp_idx);

        model_ = m_1D(dp_idx+1:end);
        model_(end+1:length(m_1D)) = nan;
        subMoho_model(i,j,:) = model_;         % model matrix

        depth_ = dp_arr_trim(dp_idx+1:end)';
        depth_(end+1:length(m_1D)) = nan;
        subMoho_depth(i,j,:) = depth_;         % depth matrix mapped onto model points

        depth_diff = depth_ - depth_(1);
        subMoho_depthdiff(i,j,:) = depth_diff; % relative depth matrix mapped onto model points

    end

end

close(h)

last_nonNan_idx  = find(squeeze(any(any(~isnan(subMoho_model),1),2)),1,'last');  % last non-nan in depth-axis/z-axis
subMoho_model_trim = subMoho_model(:,:,1:last_nonNan_idx);

save([outDir_plot_temp, 'subMoho_model_trim.mat'], 'subMoho_model_trim')
save([outDir_plot_temp, 'subMoho_depth.mat'], 'subMoho_depth')
save([outDir_plot_temp, 'subMoho_depthdiff.mat'], 'subMoho_depthdiff')
clear subMoho_model subMoho_model_trim subMoho_depth subMoho_depthdiff

% ---- detach the model within slab ----

h = waitbar(0,'Detaching model within slab...');

slab_model = []; slab_depth = []; slab_depthdiff = [];
for i = 1:nI

    waitbar(i/nI, h, sprintf('Processing slice %d of %d', i, nI));

    for j = 1:length(model_hanged(1,:,1))

        m_1D = squeeze(model_hanged(i,j,:));
        i_1D = basement(i,j);
        j_1D = moho(i,j);

        dp_idx = find((dp_hang_array<i_1D) & (dp_hang_array>j_1D));

        model_ = m_1D(dp_idx);
        model_(end+1:length(m_1D)) = nan;
        slab_model(i,j,:) = model_;         % model matrix

        depth_ = dp_hang_array(dp_idx)';
        depth_(end+1:length(m_1D)) = nan;
        slab_depth(i,j,:) = depth_;         % depth matrix mapped onto model points

        depth_diff = depth_ - depth_(1);
        slab_depthdiff(i,j,:) = depth_diff; % relative depth matrix mapped onto model points

    end

end

close(h)

last_nonNan_idx  = find(squeeze(any(any(~isnan(slab_model),1),2)),1,'last');  % last non-nan in depth-axis/z-axis
slab_model_trim = slab_model(:,:,1:last_nonNan_idx);

save([outDir_plot_temp, 'slab_model_trim.mat'], 'slab_model_trim')
save([outDir_plot_temp, 'slab_depth.mat'], 'slab_depth')
save([outDir_plot_temp, 'slab_depthdiff.mat'], 'slab_depthdiff')
clear slab_model slab_model_trim slab_depth slab_depthdiff
