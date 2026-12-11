%% Export horizon data to CSV for all participants
clc; close all; clear;

data_path = 'D:\InformationGatheringMRI\BEH\';

% get foldernames
files1 = dir(data_path);
matches = regexp({files1([files1.isdir]).name}, {'^\d+|^A\d+'});
bool = cellfun(@(x) any(x), matches);
files = files1(bool);

numSubjects = length(files);

% preallocate accumulators
allSubject   = {};
allCondition = {};
allNumCues   = [];

for i = 1:numSubjects
    subject = files(i).name;
    beh_dir = [data_path subject '\'];
    cd(beh_dir);

    pattern = [num2str(subject) '_trials.mat'];
    fileInfo = dir(pattern);

    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error(['No trials file found for subject ' subject]);
    end

    % --- identical processing to your original "For Horizons" block ---
    data = [trials.trial(:,26) trials.trial(:,25)];
    data = padarray(data,1,1,'pre');
    onebin = cumsum(data(:,1) == 1);
    num_cues = accumarray(onebin, data(:,1) == 0);
    num_cues(length(num_cues)) = [];
    num_cues = num_cues + 1;
    conds = data(data(:,1) == 1,2);
    conds(1) = [];
    % --------------------------------------------------------------

    nTrials = length(conds);
    condLabels = repmat({'Short'}, nTrials, 1);
    condLabels(conds == 2) = {'Long'};

    allSubject   = [allSubject;   repmat({subject}, nTrials, 1)];
    allCondition = [allCondition; condLabels];
    allNumCues   = [allNumCues;   num_cues];
end

T = table(allSubject, allCondition, allNumCues, ...
    'VariableNames', {'SubjectID','Condition','NumCuesObserved'});

outFile = fullfile(data_path, 'horizon_data_all_subjects.csv');
writetable(T, outFile);
disp(['CSV exported to: ' outFile]);