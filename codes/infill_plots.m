
load('/Volumes/Asif_disk1/Codes/plotStingrayInversion/outputs/temp/subMoho_model_trim.mat')

model = subMoho_model_trim;

model_del = log(model) - log(8.1);

figure(1), clf

for i = 1:5:length(model_del(1,1,:))

figure(1), clf
contourf((squeeze(model_del(:,:,i)))')
%caxis([1.5 8.1])
colormap(flip(jet))
colorbar
title(string(i))
saveas(gcf, append('/Users/asifashraf/Documents/Manuscripts/UO_tomography3/figures/notFilled/', string(i), '.png'))

end

load('/Users/asifashraf/Documents/code_repo/plotStingrayInversion/outputs/infill/subMoho_model_infill.mat');

srModel_trim_inFill = imgaussfilt3(subMoho_model_infill, 10);

figure(1), clf

for i = 1:5:length(srModel_trim_inFill(1,1,:))

figure(1), clf
contourf((squeeze(srModel_trim_inFill(:,:,i)))', [1.5:.5:8.1])
caxis([1.5 8.1])
colormap(flip(jet))
colorbar
title(string(i))
saveas(gcf, append('/Users/asifashraf/Documents/Manuscripts/UO_tomography3/figures/inFilled_filt/', string(i), '.png'))

end

