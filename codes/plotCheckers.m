disp('  ')
chk_model = string(input('Input path to original srModel wiithout checkers:'));
chk = load(chk_model);

chkModel = 1./chk.srModel.P.u;
intModel = 1./int.srModel.P.u;
invModel = 1./inv.srModel.P.u;

pert_int = intModel - chkModel;
pert_inv = intModel - invModel;

if check_map ==1
    for i = 1:length(int.srModel.zg)
    
        dp = int.srModel.zg(i);
        pert_int_map = squeeze(pert_int(:,:,i));
        pert_inv_map = squeeze(pert_inv(:,:,i));

        fig = figure('Position', [10 10 1400 600]);

        subplot(1,2,1)
        [C, h] = contourf(inv.srModel.LON, inv.srModel.LAT, pert_int_map);
        colormap(flip(jet(13)))
        colorbar
        xlim([ln_min ln_max]); ylim([lt_min lt_max])
        title(append('Initial model perturb at ', string(dp)))
        set(gca, 'FontSize', 16)

        subplot(1,2,2)
        [C, h] = contourf(inv.srModel.LON, inv.srModel.LAT, pert_inv_map);
        colormap(flip(jet(13)))
        colorbar
        xlim([ln_min ln_max]); ylim([lt_min lt_max])
        title(append('Initial model perturb at ', string(dp)))
        set(gca, 'FontSize', 16)

        exportgraphics(fig, append(outDir_plot_mapSec, 'mapSec_checker_', string(i), '.png'), 'Resolution', 300)
        close all

    end
end
