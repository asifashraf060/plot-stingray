% to calculate a 2-D similarity index map based on imported average Vp depth profile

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

clear txts
for i = 1:t_total
    txts(i).direc = input(append('Enter avg dp profile directory (', string(i), ...
                                '/', string(t_total), '): ' ));
    txts(i).name  = input('   name:');
end

for i = 1:t_total

    T = readtable(txts(i).direc);
    d = T.Dp; v = T.Vp;

    for j = 1:length(Vp_woSlab)
        
        v_2D = squeeze(Vp_woSlab(j,:,:));

        for k = 1:width(Vp_woSlab)
            
            v_1D = v_2D(k,:);

            v_interp = interp1(dp_hang_array, v_1D, d);

            dff = abs(v - v_interp);
            RMSdff = rms(dff(~isnan(dff)));
            
            s_idx(k,:) = RMSdff;

        end

        s2_idx(j,:) = s_idx;

    end

    sm_idx = rescale((-1.* (s2_idx-max(max(s2_idx)))), 0, 1);

    figure(110), clf
    contourf(inv.srModel.LON, inv.srModel.LAT, sm_idx, 'LineStyle','none')
    [CA, TV, TL] = custom_color(0, 1, 11, 'winter');
    colormap((CA))
    colorbar('Ticks', TV, 'TickLabels', TL)
    run('load_shapefiles.m')
    run('plot_shapefiles.m')
    hold on
    contour(inv.srModel.LON, inv.srModel.LAT, sm_idx, [0.9 0.9], 'LineStyle','-', 'LineColor','r', 'LineWidth',3)

    xlim([ln_min ln_max]); ylim([lt_min lt_max])
    xlim([-125.5 -123]); ylim([42 44.2])

    set(gca, 'FontSize', 16)
    exportgraphics(gcf, '/Users/asifashraf/University of Oregon Dropbox/Asif Ashraf/Cascadia_Figures/2ND Paper/matlab/x_section_main/onFran_siletz.jpg', 'Resolution', 300);


end























