
function ConvertMarsBartoNiftii(output_dir,reference_img)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Convert MarsBaR ROIs (.mat) to binary NIfTI masks
% K. Kadri 2025
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ---- Add MarsBaR ----
addpath('C:\Users\Kenza Kedri\Documents\marsbar-0.45\marsbar-0.45');
marsbar('on');

%% ---- Paths ----


% IMPORTANT: use a beta image from your FIRST-LEVEL MODEL
% reference_img = 'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev.nii';
roi_space = mars_space(reference_img);

Vref = spm_vol(reference_img);

%% ---- Get all ROI files ----
roi_files = dir(fullfile(output_dir, '*_roi.mat'));

%% ---- Convert each ROI ----
for r = 1:length(roi_files)

    roi_path = fullfile(output_dir, roi_files(r).name);
    out_name = fullfile(output_dir, ...
        strrep(roi_files(r).name, '_roi.mat', '.nii'));

    mars_rois2img(roi_path, out_name, roi_space, 'i');

end

disp('All ROIs converted to NIfTI successfully.')
end