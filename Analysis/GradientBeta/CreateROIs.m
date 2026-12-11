%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Create ROIs
% 
% K.Kadri 2025
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear all; close all
addpath 'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta'
addpath('C:\Users\Kenza Kedri\Documents\marsbar-0.45\marsbar-0.45'); % Uncomment and edit if needed
marsbar('on');
templatefile = 'C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev.nii';
V = spm_vol('C:\Users\Kenza Kedri\Documents\GitHub\TrHuMRI\Analysis\GradientBeta\dev.nii');
dim = V.dim;

roi_start = [3, 17, 58];
roi_end =  [3 54 4];
% roi_end = [-6, 58, 13];
numROIs = 10;       % total ROIs
radius = 3;        % ROI radius in mm

outputdir = ['D:\InformationGatheringMRI\derivatives\Analysis\TreasHunt_gradient\MarsBaR_rois_L' num2str(numROIs)];

if ~exist(outputdir,'dir')
    mkdir(outputdir)
end




%% ---- Generate equidistant coordinates ----
x_coords = linspace(roi_start(1), roi_end(1), numROIs);
y_coords = linspace(roi_start(2), roi_end(2), numROIs);
z_coords = linspace(roi_start(3), roi_end(3), numROIs);

ROIs = [x_coords' y_coords' z_coords'];

%% ---- Create and save MarsBaR ROIs ----
for r = 1:numROIs
    
    center = ROIs(r,:);
    
    % Create spherical ROI (MNI space, mm)
    roi = maroi_sphere(struct( ...
        'centre', center, ...
        'radius', radius));
    
    % Give it a name
    roi = label(roi, ...
        ['ROI_' sprintf('%02d',r) '_r' num2str(radius) 'mm']);
    
    % Save ROI object
    saveroi(roi, fullfile(outputdir, ...
        ['ROI_' sprintf('%02d',r) '_r' num2str(radius) 'mm_roi.mat']));
    
end

disp('MarsBaR spherical ROIs successfully created.')

%% convert it to niftii


ConvertMarsBartoNiftii(outputdir,templatefile)