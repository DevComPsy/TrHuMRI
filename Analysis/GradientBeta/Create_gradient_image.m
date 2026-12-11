%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Create Gradient figure
% 
% K.Kadri 2025
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
write_gradient_imcalc = 0;
if write_gradient_imcalc
matlabbatch{1}.spm.util.imcalc.input = {
                                        'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev.nii,1'
                                        'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\prob_choice.nii,1'
                                        % 'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\toteminus.nii,1'
                                        'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\trial_no.nii,1'
                                        };
matlabbatch{1}.spm.util.imcalc.output = 'P_choice_imcalc';
matlabbatch{1}.spm.util.imcalc.outdir = {'D:\InformationGatheringMRI\derivatives\Analysis\TreasHunt_gradient'};
matlabbatch{1}.spm.util.imcalc.expression = '(abs(i1) > abs(i2) & abs(i1) > abs(i3)) * 1 + (abs(i2) > abs(i1) & abs(i2) > abs(i3)) * 2 + (abs(i3) > abs(i1) & abs(i3) > abs(i2)) * 3';

% matlabbatch{1}.spm.util.imcalc.expression = '(abs(i1) >= abs(i2) & abs(i1) >= abs(i3) & abs(i1) >= abs(i4)) * 1 +  (abs(i2) > abs(i1) & abs(i2) >= abs(i3) & abs(i2) >= abs(i4)) * 2 +  (abs(i3) > abs(i1) & abs(i3) > abs(i2) & abs(i3) >= abs(i4)) * 3 +  (abs(i4) > abs(i1) & abs(i4) > abs(i2) & abs(i4) > abs(i3)) * 4';


matlabbatch{1}.spm.util.imcalc.var = struct('name', {}, 'value', {});
matlabbatch{1}.spm.util.imcalc.options.dmtx = 0;
matlabbatch{1}.spm.util.imcalc.options.mask = 0;
matlabbatch{1}.spm.util.imcalc.options.interp = 1;
matlabbatch{1}.spm.util.imcalc.options.dtype = 4;

    spm_jobman('run',matlabbatch(1));    


end
%% Load NIfTI volumes
nii1 = niftiread('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev_z.nii');
nii2 = niftiread('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\prob_choice_z.nii');
% nii2 = niftiread('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\toteminus.nii');
nii3 = niftiread('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\trial_no_z.nii');

% Convert to double for safety
nii1_z = double(nii1);
nii2_z = double(nii2);
nii3_z = double(nii3);

%% Z-score each volume across all voxels
% Only use non-zero voxels for computing mean/std (to ignore background)
% Z-score each volume across all voxels (excluding zeros AND NaNs)
global_zscore = 0;
if global_zscore
mask1 = nii1 ~= 0 & ~isnan(nii1);
mask2 = nii2 ~= 0 & ~isnan(nii2);
mask3 = nii3 ~= 0 & ~isnan(nii3);

nii1_z = zeros(size(nii1));
nii2_z = zeros(size(nii2));
nii3_z = zeros(size(nii3));

nii1_z(mask1) = (nii1(mask1) - mean(nii1(mask1))) / std(nii1(mask1));
nii2_z(mask2) = (nii2(mask2) - mean(nii2(mask2))) / std(nii2(mask2));
nii3_z(mask3) = (nii3(mask3) - mean(nii3(mask3))) / std(nii3(mask3));
end

% Initialize label map with zeros
label = zeros(size(nii1));

% Loop through voxels and compare z-scored absolute values
for x = 1:size(nii1_z,1)
    for y = 1:size(nii1_z,2)
        for z = 1:size(nii1_z,3)
            v1 = abs(nii1_z(x,y,z));
            v2 = abs(nii2_z(x,y,z));
            v3 = abs(nii3_z(x,y,z));

            if v1 > v2 && v1 > v3
                label(x,y,z) = 1;
            elseif v2 > v1 && v2 > v3
                label(x,y,z) = 2;
            elseif v3 > v1 && v3 > v2
                label(x,y,z) = 3;
            else
                label(x,y,z) = 0; % tie or all equal
            end
        end
    end
end
fprintf('Label 1 (dev):        %d voxels\n', sum(label(:) == 1));
fprintf('Label 2 (prob_choice): %d voxels\n', sum(label(:) == 2));
fprintf('Label 3 (trial_no):   %d voxels\n', sum(label(:) == 3));
%% Save result as NIfTI

V = spm_vol('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev.nii');
V.fname = 'D:\InformationGatheringMRI\derivatives\Analysis\TreasHunt_gradient\Gradient_z.nii';
V.dt = [spm_type('uint8') 0];  % use uint8 datatype, no scaling needed
V.pinfo = [1; 0; 0];           % slope=1, intercept=0, offset=0
spm_write_vol(V, label);
write = 1;
if write == 1
    info = niftiinfo('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev.nii');
    outFile = 'D:\InformationGatheringMRI\derivatives\Analysis\TreasHunt_gradient\P_choice_nifti.nii';

    % Reset scaling to avoid intermediate values in viewer
    info.MultiplicativeScaling = 1;  
    info.AdditiveOffset = 0;
    info.Datatype = 'uint8';         % label map only needs 0-3
    info.BitsPerPixel = 8;

    niftiwrite(uint8(label), outFile, info, 'Compressed', false);
end
%% Abs
nii_all = cat(4, nii1_z, nii2_z, nii3_z);

% Compute mean of absolute beta per ROI and contrast (no normalization)
nROI = 3;
nMaps = 3;
mean_abs_beta = zeros(nROI, nMaps);
sem_abs_beta  = z1eros(nROI, nMaps);  % standard error

for r = 1:nROI
    roi_mask = (label == r);
    for m = 1:nMaps

        roi_values = nii_all(:,:,:,m);
        roi_voxels = abs(roi_values(roi_mask));
        mean_abs_beta(r,m) = mean(abs(roi_values(roi_mask)), 'omitnan');
        sem_abs_beta(r,m)  = std(abs(roi_values(roi_mask)), 'omitnan')/29;

    end
end
% --- Plot grouped bar plot with error bars ---
figure('Color','white');
h = bar(mean_abs_beta); % demeaned for visualization
hold on;

% Color bars by contrast
bar_colors = [
    1 0 1;    % dev → pink
    0 1 0;    % prob_choice → green
    1 0 0];   % trial_no → red
for m = 1:length(h)
    h(m).FaceColor = bar_colors(m,:);
end

% Add error bars
ngroups = nROI;
nbars = nMaps;
groupwidth = min(0.8, nbars/(nbars + 1.5));

for i = 1:nbars
    x = (1:ngroups) - groupwidth/2 + (2*i-1) * groupwidth/(2*nbars);
    errorbar(x, mean_abs_beta(:,i), sem_abs_beta(:,i), ...
        'k', 'linestyle', 'none', 'LineWidth', 1);
end

% X-axis labels and colors
% roi_colors = [
%     1 0 1;  % ROI1
%     0 1 0;  % ROI2
%     1 0 0]; % ROI3

roi_labels = {'Anterior','Medial','Posterior'};
xticks(1:nROI);
xticklabels(roi_labels);
xtickangle(45);
ax = gca;
ax.FontSize = 18;  % tick labels font size
% for i = 1:length(roi_labels)
%     ax.XAxis.TickLabel{i} = ['\color[rgb]{' num2str(roi_colors(i,1)) ',' ...
%                               num2str(roi_colors(i,2)) ',' num2str(roi_colors(i,3)) '}' roi_labels{i}];
% end

% Legend and axis labels
lgd = legend({'\DeltaES', 'DCS', 'Urgency Signal'}, 'Location', 'northoutside','Orientation','horizontal');
lgd.FontSize = 18;
ylabel('Mean |Beta|','FontSize',18);
xlabel('dmPFC regions','FontSize',18);

% Remove title
% title('Mean Absolute Beta Values by ROI and Contrast');

box off;
hold off;



%% Left x n rois
roi_folder = 'D:\InformationGatheringMRI\derivatives\Analysis\TreasHunt_gradient\MarsBaR_rois_L10';
beta_maps = cat(4, nii1_z, nii2_z, nii3_z); % already loaded
nMaps = size(beta_maps, 4);

% List of ROI files
roi_files_struct = dir(fullfile(roi_folder, 'ROI*.nii'));
% Exclude resliced files

roi_files = fullfile({roi_files_struct.folder}, {roi_files_struct.name});
nROI = length(roi_files);

% Preallocate mean absolute beta matrix
mean_abs_beta = zeros(nROI, nMaps);
% sem_abs_beta  = zeros(nROI, nMaps);  % standard error

% Loop over ROIs
for r = 1:nROI
    % Load ROI header
    roi_mask = niftiread(roi_files{r});
    roi_mask     = roi_mask > 0;
    % Loop over beta maps
    for m = 1:nMaps
        beta_values = beta_maps(:,:,:,m);
        mean_abs_beta(r,m) = mean(abs(beta_values(roi_mask)), 'omitnan');
        sem_abs_beta(r,m)  = std(abs(roi_values(roi_mask)), 'omitnan')/sqrt(29);

    end
end



%


figure('Color','white'); hold on;

% Data
% mean_abs_beta: nROI x nMaps
% sem_abs_beta: nROI x nMaps
% nROI = 8; nMaps = 3;


% Create grouped bar
h = bar(mean_abs_beta);  % grouped bars
nROI = size(mean_abs_beta,1);
nMaps = size(mean_abs_beta,2);

% Set bar colors
bar_colors = [
    1 0 1;   % dev → pink
    0 1 0;   % prob_choice → green
    1 0 0];  % trial_no → red

for i = 1:nMaps
    h(i).FaceColor = bar_colors(i,:);
end

% Add error bars
groupwidth = min(0.8, nMaps/(nMaps + 1.5));
for i = 1:nMaps
    % x positions for each bar in group
    x = (1:nROI) - groupwidth/2 + (2*i-1) * groupwidth/(2*nMaps);
    errorbar(x, mean_abs_beta(:,i), sem_abs_beta(:,i), 'k', ...
        'linestyle','none', 'LineWidth',1);
end

% X-axis labels
roi_labels = {'ROI-1','ROI-2','ROI-3','ROI-4','ROI-5','ROI-6','ROI-7','ROI-8','ROI-9','ROI-10'};
xticks(1:nROI);
xticklabels(roi_labels);
xtickangle(45);

% Color x-axis labels by ROI group
roi_colors = [
    1 0 0;  % ROI1
    1 0 0;  % ROI2
    1 0 0;  % ROI3
    0 1 0;  % ROI4
    0 1 0;  % ROI5
    0 1 0;  % ROI6
    1 0 1;  % ROI7
    1 0 1]; % ROI8

ax = gca;
% for i = 1:nROI
%     ax.XAxis.TickLabel{i} = ['\color[rgb]{' num2str(roi_colors(i,1)) ',' ...
%                               num2str(roi_colors(i,2)) ',' num2str(roi_colors(i,3)) '}' roi_labels{i}];
% end

ylabel('Mean |Beta|');
xlabel('ROI');
legend({'Dev','Prob Choice','Trial No'}, 'Location','northoutside','Orientation','horizontal');
box off;


%% STATS
clear maskBeta_ind

trial_no = 'D:\InformationGatheringMRI\1stL\trialNum_unsmoothed';
probchoice = 'D:\InformationGatheringMRI\1stL\probchoice_unsmoothed';
dev = 'D:\InformationGatheringMRI\1stL\deltaEV_unsmoothed';

% List of participant beta masks
% Trial number
trial_2nd_level = 'D:\InformationGatheringMRI\2ndL\trialNum_unsmoothed\trial_num';
trial_1st = 'D:\InformationGatheringMRI\1stL\trialNum_unsmoothed\';
%DEV
deltaev_2nd = 'D:\InformationGatheringMRI\2ndL\deltaEV_unsmoothed\daEV';
deltaev_1st = 'D:\InformationGatheringMRI\1stL\deltaEV_unsmoothed';
%Prob_choice
prob_choice_2nd = 'D:\InformationGatheringMRI\2ndL\probchoice_unsmoothed\prob_choice';
prob_choice_1st = 'D:\InformationGatheringMRI\1stL\probchoice_unsmoothed\';

for r = 1:nROI
 
    [maskBetas, ~, ~, ~] = extractMaskBetas_fast(roi_files{r}, deltaev_2nd,     deltaev_1st,     0);
    sem_abs_beta(r,1)    = std(nanmean(maskBetas,2));
    maskBeta_ind(r,:,1)  = mean(abs(maskBetas),2);

    [maskBetas, ~, ~, ~] = extractMaskBetas_fast(roi_files{r}, prob_choice_2nd, prob_choice_1st, 0);
    sem_abs_beta(r,2)    = std(nanmean(maskBetas,2));
    maskBeta_ind(r,:,2)  = mean(abs(maskBetas),2);

    [maskBetas, ~, ~, ~] = extractMaskBetas_fast(roi_files{r}, trial_2nd_level, trial_1st,       0);
    sem_abs_beta(r,3)    = std(nanmean(maskBetas,2));
    maskBeta_ind(r,:,3)  = mean(abs(maskBetas),2);
end


mask_ind = squeeze(mean(maskBeta_ind,2));

figure('Color','white'); hold on;

% Data
% mean_abs_beta: nROI x nMaps
% sem_abs_beta: nROI x nMaps
% nROI = 8; nMaps = 3;


% Create grouped bar
h = bar(mask_ind);  % grouped bars
nROI = size(mask_ind,1);
nMaps = size(mask_ind,2);

% Set bar colors
bar_colors = [
    1 0 1;   % dev → pink
    0 1 0;   % prob_choice → green
    1 0 0];  % trial_no → red

for i = 1:nMaps
    h(i).FaceColor = bar_colors(i,:);
end

% Add error bars
groupwidth = min(0.8, nMaps/(nMaps + 1.5));
for i = 1:nMaps
    % x positions for each bar in group
    x = (1:nROI) - groupwidth/2 + (2*i-1) * groupwidth/(2*nMaps);
    % errorbar(x, mean_abs_beta(:,i), sem_abs_beta(:,i), 'k', ...
    %     'linestyle','none', 'LineWidth',1);
end

% X-axis labels
roi_labels = {'ROI-1','ROI-2','ROI-3','ROI-4','ROI-5','ROI-6','ROI-7','ROI-8','ROI-9','ROI-10'};
xticks(1:nROI);
xticklabels(roi_labels);
xtickangle(45);

% Color x-axis labels by ROI group
roi_colors = [
    1 0 0;  % ROI1
    1 0 0;  % ROI2
    1 0 0;  % ROI3
    0 1 0;  % ROI4
    0 1 0;  % ROI5
    0 1 0;  % ROI6
    1 0 1;  % ROI7
    1 0 1]; % ROI8

ax = gca;
% for i = 1:nROI
%     ax.XAxis.TickLabel{i} = ['\color[rgb]{' num2str(roi_colors(i,1)) ',' ...
%                               num2str(roi_colors(i,2)) ',' num2str(roi_colors(i,3)) '}' roi_labels{i}];
% end

% ylim([7 14])
ylabel('Mean |Beta|');
xlabel('ROI');
% legend({'Dev','Prob Choice','Trial No'}, 'Location','northoutside','Orientation','horizontal');
box off;
