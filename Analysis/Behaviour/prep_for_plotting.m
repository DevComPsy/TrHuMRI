%% For plotting behavioural data
clc; close all; clear;

%initialise paths
data_path = 'D:\InformationGatheringMRI\BEH\';
% addpath(genpath('D:\BE Code\gen_funct-master'));
% addpath(genpath('D:\Observational Study\Information_gathering-main\Analysis'));

%get foldernames
files1 = dir(data_path);

%remove elements that are not participant folders
matches = regexp({files1([files1.isdir]).name}, {'^\d+|^A\d+'});
bool = cellfun(@(x) any(x), matches);
files = files1(bool);

% exclude participants not in the fMRI analysis (N = 28)
excluded_IDs = {'106', '122'};
files = files(~ismember({files.name}, excluded_IDs));

% Set up figure for subplots
figure;
numSubjects = length(files); % total number of subjects
numRows = ceil(sqrt(numSubjects)); % calculate grid layout for subplots
numCols = ceil(numSubjects / numRows);

means = [];

%% For Horizons
for i = 1:numSubjects
    %subject loop begins
    subject = files(i).name;

    %make sure we're in correct subject folder
    beh_dir = [data_path subject '\'];
    cd(beh_dir);

    % load trial file
    pattern = [num2str(subject) '_trials.mat'];
    fileInfo = dir(pattern);

    % Check if a matching file was found
    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error('No file matching the pattern was found.');
    end

    % Process data to obtain number of cues observed per game
    data = [trials.trial(:,26) trials.trial(:,25)];
    data = padarray(data,1,1,'pre');
    onebin = cumsum(data(:,1) == 1);
    num_cues = accumarray(onebin, data(:,1) == 0);
    num_cues(length(num_cues)) = [];
    num_cues = num_cues + 1;
    conds = data(data(:,1) == 1,2);
    conds(1) = [];
    new_matrix = [conds, num_cues];

    means_short(i) = mean(new_matrix(new_matrix(:,1) == 1, 2));
    means_long(i) =  mean(new_matrix(new_matrix(:,1) == 2, 2));

    % Get histogram data
    x = new_matrix(new_matrix(:,1) == 1, 2);
    y = new_matrix(new_matrix(:,1) == 2, 2);
    binRange = 0:1:12;
    hcx = histcounts(x, [binRange Inf]);
    hcy = histcounts(y, [binRange Inf]);

    % Plot in a subplot for each subject
    subplot(numRows, numCols, i);
    bar(binRange, [hcx; hcy]');
    title(['Subject ID: ' subject]);
    xlabel('Cues Observed Before Response');
    ylabel('Frequency');
    legend('Short', 'Long');
end

% Adjust layout for readability
sgtitle('Histograms of Cues Observed per Subject');

%% For Points
for i = 1:numSubjects
    %subject loop begins
    subject = files(i).name;

    %make sure we're in correct subject folder
    beh_dir = [data_path subject '\'];
    cd(beh_dir);

    % load trial file
    pattern = [num2str(subject) 'beh_regs.mat'];
    fileInfo = dir(pattern);

    % Check if a matching file was found
    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error('No file matching the pattern was found.');
    end

    %remove NaNs from points
    % for m = 1:4
    %     beh_regs(m).points(isnan(beh_regs(m).points) | beh_regs(m).points == 2) = [];
    % end

    for m = 1:4
        beh_regs(m).points(isnan(beh_regs(m).points)) = [];
    end

    all_points = vertcat(beh_regs(1).points, beh_regs(2).points, ...
        beh_regs(3).points, beh_regs(4).points);

    % Create histograms of points per subject
    x = all_points;
    binRange = -2:1:2;
    hc = histcounts(x, [binRange Inf]);

    % Plot in a subplot for each subject
    subplot(numRows, numCols, i);
    bar(binRange, hc);
    title(['Subject ID: ' subject]);
    xlabel('Points Obtained Per Game');
    ylabel('Frequency');
    ylim([0, 200]);
end

% Adjust layout for readability
sgtitle('Histograms of Points per Subject');

%% For correlations between outcome and response
for i = 1:numSubjects
    %subject loop begins
    subject = files(i).name;

    %make sure we're in correct subject folder
    beh_dir = [data_path subject '\'];
    cd(beh_dir);

    % load onsets file
    pattern = [num2str(subject) 'onsets_struct.mat'];
    fileInfo = dir(pattern);

    % Check if a matching file was found
    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error('No file matching the pattern was found.');
    end

    % load trial file
    pattern = [num2str(subject) 'beh_regs.mat'];
    fileInfo = dir(pattern);

    % Check if a matching file was found
    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error('No file matching the pattern was found.');
    end

    %remove NaNs from points
    for m = 1:4
        beh_regs(m).points(isnan(beh_regs(m).points)) = [];
    end


    %remove outcomes without response
    for m = 1:4
        beh(m).outcome(beh_regs(m).points == -1) = [];
    end

    all_outcomes = vertcat(beh(1).outcome, beh(2).outcome, ...
        beh(3).outcome, beh(4).outcome);

    all_response = vertcat(beh(1).response, beh(2).response, ...
        beh(3).response, beh(4).response);

    % Create histograms of points per subject


    % Plot in a subplot for each subject
    subplot(numRows, numCols, i);
    mdl = fitlm(all_outcomes,all_response);
    h = plot(mdl)
    title(['Subject ID: ' subject]);
    xlabel('Outcome Onset');
    ylabel('Response Onset');
end

% Adjust layout for readability
sgtitle('Correlation between response and outcome onsets per Subject');

%% Plot grouped horizon effect
clf;
means = [mean(means_short); mean(means_long)];
errors = [std(means_short); std(means_long)]; % Assuming you want to use standard deviation as error

h = bar(means');
h.FaceColor = 'flat';
h.CData(1,:) = [0.996 0.596 0.922];
h.CData(2,:) = [0.2 0.8 0.2];
hold on

% Add error bars
x = [1, 2]; % X positions of the bars
errorbar(x, means, errors, 'k', 'linestyle', 'none'); % 'k' for black error bars
% Add individual data points with outlines and offset
scatter(repmat(x(1) - 0.1, size(means_short)), means_short, 'filled', 'MarkerFaceColor', [0.996 0.596 0.922], 'MarkerEdgeColor', 'k');
scatter(repmat(x(2) + 0.1, size(means_long)), means_long, 'filled', 'MarkerFaceColor', [0.2 0.8 0.2], 'MarkerEdgeColor', 'k');

% Add lines between corresponding data points
for i = 1:length(means_short)
    plot([x(1) - 0.1, x(2) + 0.1], [means_short(i), means_long(i)], 'k:');
end

% Replace x-axis labels
set(gca, 'XTick', x, 'XTickLabel', {'Short', 'Long'}, 'FontSize',14);

% Add y-axis label
ylabel('Mean number of draws', 'FontSize', 14);

box off;



%% Plot grouped horizon histogram
clf;

% Plot frequency histograms (normalized to show proportions)
hold on
h1 = histogram(means_short, 'Normalization', 'probability', ...
    'FaceColor', [1 0.4 0.6], 'EdgeColor', 'k', 'FaceAlpha', 0.6);

h1.BinWidth = 0.3;

h2 = histogram(means_long, 'Normalization', 'probability', ...
    'FaceColor', [0.2 0.8 0.2], 'EdgeColor', 'k', 'FaceAlpha', 0.6);

h2.BinWidth = 0.3;

% Add legend
legend({'Short', 'Long'});

% Add labels
xlabel('Draws to a decision');
ylabel('Frequency [%]');
%title('Distribution of draws per subject (normalized)');

hold off


%% check if long and short are significantly different

[h,p,ci,stats] = ttest(means_short,means_long);
h
p
ci
stats

%% Percentage of success by participant


clear score
for i = 1:numSubjects
    clear draws lastIdx Winning_option responses points
    %subject loop begins
    subject = files(i).name;

    %make sure we're in correct subject folder
    beh_dir = [data_path subject '\'];
    cd(beh_dir);

    % load trial file
    pattern = ['*' num2str(subject) 'block_4.mat'];
    fileInfo = dir(pattern);

    % Check if a matching file was found
    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error('No file matching the pattern was found.');
    end

    % Process data to obtain number of cues observed per game
    draws = user.log(:,2);

    lastIdx = find(diff(draws) ~= 0);   % where draw changes
    lastIdx = [lastIdx' length(draws)];  % add last trial

    Winning_option = [user.log(lastIdx,13) user.log(lastIdx,14)];
    [~, maxIdx] = max(Winning_option, [], 2);

    responses = user.log(:,8);          % should already be Nx1
    responses = responses(:);           % force column shape

    hasResponse = responses ~= 0 & ~isnan(responses);

    isLastTrial = false(size(responses));  % now guaranteed Nx1
    isLastTrial(lastIdx) = true;

    invalidResponses = hasResponse & ~isLastTrial;

    if any(invalidResponses)
        warning('There are responses outside lastIdx trials!');
        find(invalidResponses)
    end
    responses = responses(lastIdx);
    points = double(responses== maxIdx);


    score(i,:) = [sum(points==0) sum(points==1)];

end

incorrect = score(:,1);
correct   = score(:,2);

mean_incorrect = mean(incorrect);
mean_correct   = mean(correct);

figure; hold on;

% Plot individual data
scatter(ones(size(incorrect)), incorrect, 60, 'filled');
scatter(2*ones(size(correct)), correct, 60, 'filled');

% Plot means
plot(1, mean_incorrect, 'ko', 'MarkerSize', 12, 'LineWidth', 2);
plot(2, mean_correct,   'ko', 'MarkerSize', 12, 'LineWidth', 2);

% Formatting
xlim([0.5 2.5])
xticks([1 2])
xticklabels({'Incorrect (Col 1)', 'Correct (Col 2)'})
ylabel('Percentage')
title('Mean and Individual Percentages')

box off
set(gca,'FontSize',12)

%% based on points

%% For Points
for i = 1:numSubjects
    %subject loop begins
    subject = files(i).name;

    %make sure we're in correct subject folder
    beh_dir = [data_path subject '\'];
    cd(beh_dir);

    % load trial file
    pattern = [num2str(subject) 'beh_regs.mat'];
    fileInfo = dir(pattern);

    % Check if a matching file was found
    if ~isempty(fileInfo)
        load(fileInfo(1).name);
        disp(['Loaded file: ' fileInfo(1).name]);
    else
        error('No file matching the pattern was found.');
    end

    %remove NaNs from points
    % for m = 1:4
    %     beh_regs(m).points(isnan(beh_regs(m).points) | beh_regs(m).points == 2) = [];
    % end

    for m = 1:4
        beh_regs(m).points(isnan(beh_regs(m).points)) = [];
    end

    all_points = vertcat(beh_regs(1).points, beh_regs(2).points, ...
        beh_regs(3).points, beh_regs(4).points);

    % Create histograms of points per subject

    counts(i,1) = sum(all_points == -1);
    counts(i,2) = sum(all_points == -2);
    counts(i,3)      = sum(all_points == 2);
    percent(i,:) = counts(i,:) / length(all_points) * 100; % percentage


end

figure('Color','white'); hold on;

% Define colors
colorTimeout   = [0.6 0.6 0.6];
colorIncorrect = [1 0 0];
colorCorrect   = [0 0.7 0];

% X positions for the three trial types
xPos = [1 2 3];

numSubjects = size(percent,1);

% Plot lines for each participant (light gray)
for i = 1:numSubjects
    plot(xPos, percent(i,:), '-', 'Color', [0.6 0.6 0.6 0.3]); % semi-transparent gray lines
end

% Scatter individual data with black border
scatter(ones(numSubjects,1), percent(:,1), 60, colorTimeout, 'filled', 'MarkerEdgeColor','k');    % timeout
scatter(2*ones(numSubjects,1), percent(:,2), 60, colorIncorrect, 'filled', 'MarkerEdgeColor','k'); % incorrect
scatter(3*ones(numSubjects,1), percent(:,3), 60, colorCorrect, 'filled', 'MarkerEdgeColor','k');   % correct

% Plot means on top
plot(1, mean(percent(:,1)), 'ko', 'MarkerSize',12,'LineWidth',2);
plot(2, mean(percent(:,2)), 'ko', 'MarkerSize',12,'LineWidth',2);
plot(3, mean(percent(:,3)), 'ko', 'MarkerSize',12,'LineWidth',2);

% Formatting
xlim([0.5 3.5])
xticks([1 2 3])
xticklabels({'Timeout','Incorrect','Correct'})
ylabel('Percentage (%)')
% title('Trial percentages per participant')
box off
set(gca,'FontSize',12)


% percent = numSubjects × 3 (columns = Timeout, Incorrect, Correct)
numSubjects = size(percent,1);

% Create table for repeated measures
T = array2table(percent, 'VariableNames', {'Timeout','Incorrect','Correct'});

% Define repeated measures model
rm = fitrm(T,'Timeout-Correct~1');  % ~1 means no between-subject factor

% Run repeated-measures ANOVA
ranovatbl = ranova(rm);

% Display results
disp(ranovatbl)