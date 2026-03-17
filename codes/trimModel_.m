%% subroutine to trim the model based on ray coverage

% ---- identify limits of ray coverage in 3-D ----

ln_lim_idx = [r_left r_right];  % limit of lon-axis/x-axis
lt_lim_idx = [c_top c_bot];     % limit of lat-axis/x-axis

z_first_idx = find(squeeze(any(any(~isnan(model_hanged),1),2)),1,'first'); % first non-nan in depth-axis/z-axis
z_last_idx  = find(squeeze(any(any(~isnan(model_hanged),1),2)),1,'last');  % last non-nan in depth-axis/z-axis

dp_lim_idx  = [z_first_idx z_last_idx]; % limit of depth-axis/z-axis

% ---- trim srModel with ray coverage ----

srModel_trim = model_hanged(ln_lim_idx(1):ln_lim_idx(2), ...
                                lt_lim_idx(1):lt_lim_idx(2), ...
                                    dp_lim_idx(1):dp_lim_idx(2));

dp_arr_trim  = dp_hang_array(dp_lim_idx(1):dp_lim_idx(2));

Lon_trim     = inv.srModel.LON(ln_lim_idx(1):ln_lim_idx(2), ...
                                lt_lim_idx(1):lt_lim_idx(2));

Lat_trim     = inv.srModel.LAT(ln_lim_idx(1):ln_lim_idx(2), ...
                                lt_lim_idx(1):lt_lim_idx(2));

% ---- save & clear trimmed srModel to save RAM ----

save([outDir_plot_temp, 'srModel_trim.mat'], "srModel_trim" )

clear srModel_trim