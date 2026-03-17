% calculate and plot misfits from inversion

tlMisfit_dir = dir(append(files.glob_dir, '/tlMisfit*.mat'));

% plotting RMS misfit
figure(1),clf
for i = 1:length(tlMisfit_dir)
    theMisfit  = append(tlMisfit_dir(i).folder , '/' , tlMisfit_dir(i).name);
    load(theMisfit);
    figure(1)
    hold on
    plot(i, tlMisfit.wssqr, '-vr', 'MarkerFaceColor','r')
    xlabel('iteration no')
    ylabel('sec')
end
saveas(gcf, append(outDir_plot_msft, '/rms_misfit.png'))
close

%plotting observed - calculated
figure(1),clf
for i = [1 length(tlMisfit_dir)]
    theMisfit  = append(tlMisfit_dir(i).folder , '/' , tlMisfit_dir(i).name);
    load(theMisfit);
    figure(1)
    hold on
    plot(tlMisfit.res(tlMisfit.ptr), '.')
    title('Residuals (observed - calculated) in second (tlMisfit.res)', 'FontSize', 16)
    lgd = legend('it1', 'it7', 'FontSize', 12);
    lgd.Orientation = 'vertical';
    lgd.Location    = 'northeastoutside';
end
saveas(gcf, append(outDir_plot_msft, '/res.png'))
close

figure(1),clf
for ii = [1 length(tlMisfit_dir)]
    theMisfit  = append(tlMisfit_dir(ii).folder , '/' , tlMisfit_dir(ii).name);
    load(theMisfit);
    figure(1)
    hold on
    histogram(tlMisfit.res(tlMisfit.ptr), 'LineStyle','none')
    title('Residuals (observed - calculated) in second (tlMisfit.res)', 'FontSize', 16)
    lgd = legend('it1', 'it2','FontSize', 12);
    lgd.Orientation = 'vertical';
    lgd.Location    = 'northeastoutside';
end
saveas(gcf, append(outDir_plot_msft, '/res_hist.png'))
close

[srEvent.x, srEvent.y] = map2xy(srEvent.longitude, srEvent.latitude, srGeometry);

% plotting residuals as a function of offsets and in terms of stations and arrival types
for i = 1:length(unique(tlArrival.station))

    % separate the stations and arrival types
    all_stations  = unique(tlArrival.station);
    station_index = find(strcmp(all_stations(i), tlArrival.station)>0);
    phase         = unique(tlArrival.phase(station_index));

    for m = 1:length(phase)
        station_index_phaseSp = station_index(find(strcmp(phase(m), tlArrival.phase(station_index))>0));

        % Loop through the misfits of 1st and last iteration
        for k = [1 length(tlMisfit_dir)]
            theMisfit  = append(tlMisfit_dir(k).folder , '/' , tlMisfit_dir(k).name);
            load(theMisfit);
            residual  = tlMisfit.res(tlMisfit.ptr);
        

                    % loop to find the offset of the residuals
                    for j=1:length(tlArrival.eventid)
                    Station_index=find(strcmp(srStation.name(:), tlArrival.station(j)));
                    Event_index=find(srEvent.id(:) == tlArrival.eventid(j));
                    %Find station and event location in model coordinates
                    StationX=srStation.x(Station_index);
                    StationY=srStation.y(Station_index);
                    EventX=srEvent.x(Event_index);
                    EventY=srEvent.y(Event_index);
                    Offset(j)=sqrt((EventX-StationX)^2 + (EventY-StationY)^2);
                    end

            fig_no = i+m+98670;
            figure(fig_no)
            hold on
            plot(Offset(station_index_phaseSp), residual(station_index_phaseSp), '.')   
            hold on
        end
        figure(fig_no)
        lgd = legend('it1', 'it7', 'FontSize', 12);
        lgd.Orientation = 'vertical';
        lgd.Location    = 'northeastoutside';
        %ylim([-1 1])
        title(append('Plot no:', num2str(i), ' Misfit in Station: ', all_stations(i), ' ray: ', string(phase(m))), 'FontSize', 16)
        xlabel('Offset (km)')
        ylabel('Residuals (sec)')
        saveas(gcf, append(outDir_plot_msft,'/stn', char(all_stations(i)), 'ray: ', string(phase(m)),'_misfit.png'))
        close
    end
end


% plotting residuals as a function of offsets and in terms of stations and arrival types
for i = 1:length(unique(tlArrival.station))

    % separate the stations and arrival types
    all_stations  = unique(tlArrival.station);
    station_index = find(strcmp(all_stations(i), tlArrival.station)>0);
    phase         = unique(tlArrival.phase(station_index));

    for m = 1:length(phase)
        station_index_phaseSp = station_index(find(strcmp(phase(m), tlArrival.phase(station_index))>0));

        % Loop through the misfits of 1st and last iteration
        for k = [1 length(tlMisfit_dir)]
            theMisfit  = append(tlMisfit_dir(k).folder , '/' , tlMisfit_dir(k).name);
            load(theMisfit);
            residual  = tlMisfit.res(tlMisfit.ptr);
            fig_no = i+m+98670;
            figure(fig_no)
            hold on
            plot(tlArrival.eventid(station_index_phaseSp), residual(station_index_phaseSp), '.')   
            hold on
        end
        
        figure(fig_no)
        lgd = legend('it1', 'it7', 'FontSize', 12);
        lgd.Orientation = 'vertical';
        lgd.Location    = 'northeastoutside';
        %ylim([-1 1])
        title(append('Plot no:', num2str(i), ' Misfit in Station: ', all_stations(i), ' ray: ', string(phase(m))), 'FontSize', 16)
        xlabel('SHOT ID')
        ylabel('Residuals (sec)')
        saveas(gcf, append(outDir_plot_msft,'/stn', char(all_stations(i)), 'ray: ', string(phase(m)),'_misfit_shotID.png'))
        close
    end
end
