
clear; clc

% %%% load the default main omission trials configuration
gng = gngConfig; % read main configuration
% gng.folder.file_str = 'trials_o*.mat'; % indicate file name coding  (to take omission trials.mat files)
gng.folder.file_str = 'trials.mat'; % indicate file name coding  (to take regular trials.mat files)
lem_files = projectFiles(gng.data); % create file list to be processed
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% lem_files([3 7]) = [];   % removng Sep because of its low perfomance
% (this is for omission trials)

warning('off','all')
n_shuff = 300;

%%
clc; nogo = 1;
for ifile = 7 %[6 8:10]
    fprintf('File %i\n',ifile)
    save_path = lem_files(ifile).folder;
    load(lem_files(ifile).filePath,'trials')
    rat_name = lem_files(ifile).rat;
    %Builds the data in the required format. All these input/output variables
    % are described in the readme files within data folders.
    [dpca_data,firingRates,firingRatesAverage,trialNum,ind_ee] = gngPreProcess(trials,0,[29 60]); % This function cuts trial data and puts it in desired format - eg 4D or 5D matrix.
    trials(ind_ee)=[];
    % Building the linear encoding full model for each neuron in the chosen dataset. The full model includes
    % a factor each for nose poke entry, go tone onset, nogo tone
    % onset, reward delivery and first lever press during 3s go trials.
    % Input an output varibales described in the readme files.
    [K,task_Event]= gngRegression(firingRates,trials,trialNum,[],0);
    % Building the partial model excluding each of the five factors
    % described above. Input and output variables described in the
    % readme files.
    [K_npentry,~] = gngRegression(firingRates,trials,trialNum,1,0);
    [K_go,~]      = gngRegression(firingRates,trials,trialNum,2,0);
    [K_nogo,~]    = gngRegression(firingRates,trials,trialNum,3,0);
    [K_rew,~]     = gngRegression(firingRates,trials,trialNum,4,0);
    [K_lp,~]      = gngRegression(firingRates,trials,trialNum,5,0);
    % To perform a permutation test on these LEM, we repeated the full
    % and partial models but with shuffled data. This analysis is
    % repeated for user described iterations. Input and output
    % variables described in the readme files.
    for ishuff = 1:10%n_shuff
        fprintf('shuffle %i',ishuff)
        [K_shuf(:,:,:,ishuff),~]         = gngRegression(firingRates,trials,trialNum,[],1);
        [K_npentry_shuf(:,:,:,ishuff),~] = gngRegression(firingRates,trials,trialNum,1,1);
        [K_go_shuf(:,:,:,ishuff),~]      = gngRegression(firingRates,trials,trialNum,2,1);
        [K_nogo_shuf(:,:,:,ishuff),~]    = gngRegression(firingRates,trials,trialNum,3,1);
        [K_rew_shuf(:,:,:,ishuff),~]     = gngRegression(firingRates,trials,trialNum,4,1);
        [K_lp_shuf(:,:,:,ishuff),~]      = gngRegression(firingRates,trials,trialNum,5,1);
        fprintf('\n')
    end
    % Computes the F-stats for shuffles and true data to validate the
    % regression. input and output variables are described in the
    % readme file.
    [F_npentry,F_npentry_shuf,p_npentry_true,p_npentry_shuf]  = gngValidateRegression(K,K_npentry,K_shuf,K_npentry_shuf,firingRates,trialNum,1,trials);
    [F_go,F_go_shuf,p_go_true,p_go_shuf]                      = gngValidateRegression(K,K_go,K_shuf,K_go_shuf,firingRates,trialNum,2,trials);
    [F_nogo,F_nogo_shuf,p_nogo_true,p_nogo_shuf]              = gngValidateRegression(K,K_nogo,K_shuf,K_nogo_shuf,firingRates,trialNum,3,trials);
    [F_rew,F_rew_shuf,p_rew_true,p_rew_shuf]                  = gngValidateRegression(K,K_rew,K_shuf,K_rew_shuf,firingRates,trialNum,4,trials);
    [F_lp,F_lp_shuf,p_lp_true,p_lp_shuf]                      = gngValidateRegression(K,K_lp,K_shuf,K_lp_shuf,firingRates,trialNum,5,trials);
    % Identify cells where the true F-value exceeds the shuffles. Can
    % also choose to plot the histogram of F-values. Input and output
    % values described in the readme files.
    %         str3 = input('Do you want to save plots of the permutation test and the kernel? - yes or no ','s');
    n_cells_npentry =  FindCells(F_npentry,F_npentry_shuf,K,1,'no');
    n_cells_go      =  FindCells(F_go,F_go_shuf,K,1,'no');
    n_cells_nogo    =  FindCells(F_nogo,F_nogo_shuf,K,1,'no');
    n_cells_lp      =  FindCells(F_lp,F_lp_shuf,K,1,'no');
    n_cells_rew     =  FindCells(F_rew,F_rew_shuf,K,1,'no');
    % disp('Please choose a folder to save the results from the analysis.');
    % Saves the necessary lem_results for intermediate results fro each
    % animal.

    save_path_fin = fullfile(save_path,'lem_nogo1.mat');
    % save(save_path_fin,'rat_name','nogo','trials','firingRates','firingRatesAverage', ...
    %     'K','K_npentry','K_go','K_nogo','K_rew','K_lp', ...
    %     'task_Event','K_shuf','K_go_shuf','K_npentry_shuf','K_go_shuf','K_nogo_shuf','K_rew_shuf','K_lp_shuf', ...
    %     'F_npentry','F_go','F_nogo','F_rew','F_lp','F_go_shuf','F_npentry_shuf','F_nogo_shuf','F_rew_shuf','F_lp_shuf', ...
    %     'n_cells_npentry','n_cells_go','n_cells_nogo','n_cells_lp','n_cells_rew');
    clear K* F*
end
