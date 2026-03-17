
%% --- load ---
m1 = load('/Users/asifashraf/Talapas/tlOutput/260210_144836/srModel_it7.mat');
p1 = load('/Users/asifashraf/Talapas/tlOutput/260210_144836/tlPert_it7.mat');

m2 = load('/Users/asifashraf/Talapas/tlOutput/260214_014441/srModel_it7.mat');
p2 = load('/Users/asifashraf/Talapas/tlOutput/260214_014441/tlPert_it7.mat');

out_plot_dir = '/Users/asifashraf/Talapas/tlOutput/merged_model_plots/';

%% --- dws ---

[PertX, PertY, PertZ]    = meshgrid(p1.tlPert.U.P.y, p1.tlPert.U.P.x, p1.tlPert.U.P.z);
[ModelX, ModelY, ModelZ] = meshgrid(m1.srModel.yg, m1.srModel.xg, m1.srModel.zg);
dws1                     = interp3(PertX, PertY, PertZ, p1.tlPert.U.P.dws, ModelX, ModelY, ModelZ);

m1_vp = 1./m1.srModel.P.u;

m1_vp(dws1<1) = 0;  % mask with dws


[PertX, PertY, PertZ]    = meshgrid(p2.tlPert.U.P.y, p2.tlPert.U.P.x, p2.tlPert.U.P.z);
[ModelX, ModelY, ModelZ] = meshgrid(m2.srModel.yg, m2.srModel.xg, m2.srModel.zg);
dws2                     = interp3(PertX, PertY, PertZ, p2.tlPert.U.P.dws, ModelX, ModelY, ModelZ);

m2_vp = 1./m2.srModel.P.u;

m2_vp(dws2<1) = 0;  % mask with dws


dws_total = dws1 + dws2;

mask_both_nonzero = (m1_vp ~= 0) & (m2_vp ~= 0);
mask_other        = ~mask_both_nonzero;

merged = zeros(size(m1_vp));

% Case 1: both non-zero → mean
merged(mask_both_nonzero) = (m1_vp(mask_both_nonzero) + m2_vp(mask_both_nonzero)) / 2;

% Case 2: otherwise → addition
merged(mask_other) = m1_vp(mask_other) + m2_vp(mask_other);

m1.srModel.P.u = 1./merged;

srModel = m1.srModel;

save('/Users/asifashraf/Talapas/tlOutput/merged_srModel.mat','srModel')
save('/Users/asifashraf/Talapas/tlOutput/merged_dws.mat', 'dws_total')

model  = 1./srModel.P.u;

for i = 1:4:length(srModel.zg)

    dp = srModel.zg(i);
    model_mapSection = squeeze(model(:,:,i));

    figure('Position', [10 10 900 600])
    [C,h] = contourf(inv.srModel.LON, inv.srModel.LAT, model_mapSection, ...
                    1.5:.5:8.1);
    %C = CA; C(end+1,:) = 1;
    colormap(flip(jet(13)))
    caxis([1.5 8.1])
    %colorbar('Ticks', TV, 'TickLabels', TL)
    colorbar
    run('plot_shapefiles.m')

    xlim([ln_min ln_max]); ylim([lt_min lt_max])

    title(append('Map section at ', string(dp), ' km elevation'))
    set(gca, 'FontSize', 16)
    saveas(gcf, append(out_plot_dir, 'mapSec', string(i), '.png'))
    close all

end