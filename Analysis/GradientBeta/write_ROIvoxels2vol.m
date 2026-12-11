function [outfile] = write_ROIvoxels2vol(data,MNI,outfile,dummy_vol)

if nargin < 4
    dummy_vol = 'C:\Users\Kenza Kedri\Documents\MATLAB\spm12\canonical\single_subj_T1.nii';
end

if nargin < 3
    outfile = [pwd '\outfile.nii'];
end

if length(data) ~= length(MNI)
    error('datapoints in data must match number of MNI voxels')
end

if size(MNI,2) ~= 3
    MNI = MNI';
end

%% load dummy volume
V = spm_vol(dummy_vol);
[V_dat,V_XYZ] = spm_read_vols(V,0);

%% create new file
W = V;
try
    W = rmfield(W,'pinfo');
end
W.fname = outfile;

W.dt     = [spm_type('float32') spm_platform('bigend')];  % ← force float32
W.pinfo  = [1 0 0]';                                       % ← slope=1, intercept=0, no rescaling

%% fill in data
Y = nan(size(V_dat), 'single');  % ← directly create float32 NaN volume, ignore T1 data entirely

tol = 0.01; % mm tolerance, adjust if needed


for i = 1:length(data)
    idx = find(abs(V_XYZ(1,:) - MNI(i,1)) < tol & ...
               abs(V_XYZ(2,:) - MNI(i,2)) < tol & ...
               abs(V_XYZ(3,:) - MNI(i,3)) < tol);
    if ~isempty(idx)
        Y(idx) = data(i);
    end
end
% data = mean(data)+10;
% %% fill in data
% Y = V_dat;
% Y(:) = nan;
% for i = 1:length(data)
%     idx = find(V_XYZ(1,:)==MNI(i,1) ...
%         & V_XYZ(2,:)==MNI(i,2) ...
%         & V_XYZ(3,:)==MNI(i,3));
%     Y(idx) = data(i);
% end

outfile = spm_write_vol_no_rescale(W,Y);