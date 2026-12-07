% gngLinearModel fits the linear encoding model to every cell of every session
% of the chosen task rule ('regular' Go/No-go or 'omission' DRO), builds the
% shuffled (null) models, computes the partial F statistics and identifies the
% cells responsive to each task event. Configuration in gngConfig (cfg.lem).
%
% Dependencies: utilities_matlab (projectFiles)

clear; clc

rule     = 'regular';   % 'regular' (Go/No-go) or 'omission' (DRO)
saveFlag = false;       % set to true to save the results in each session folder

gng    = gngConfig;     % read main configuration
lemCfg = gng.lem.(rule);

gng.data.fileCode = lemCfg.fileCode;
lemFiles = projectFiles(gng.data); % create file list to be processed
lemFiles(ismember({lemFiles.rat},lemCfg.excludeRats)) = [];

evRefs  = gng.analysis.beh_refs;   % {'npentry','go','nogo','rew','lp'}
nShuff  = gng.lem.nShuffles;

warning('off','all')

%%
for ifile = 1:length(lemFiles)
    ratName = lemFiles(ifile).rat;
    fprintf('File %i (%s)\n',ifile,ratName)

    % load the trials, handling rat-specific peculiarities %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    fixFlag = strcmp({gng.lem.ratFix.rat},ratName) & strcmp({gng.lem.ratFix.rule},rule);
    if any(fixFlag)
        ratFix = gng.lem.ratFix(fixFlag);
        fileData = load(lemFiles(ifile).filePath,ratFix.trialsVar);
        trials   = fileData.(ratFix.trialsVar);
        if ratFix.dropPressTrials
            trials(cellfun(@length,{trials.lpressframe}) > 0) = [];
        end
    else
        load(lemFiles(ifile).filePath,'trials')
    end

    if ~isempty(lemCfg.minFrames)
        nFrames = cellfun(@(x) size(x,2),{trials.Craw});
        trials(nFrames < lemCfg.minFrames) = [];
    end

    % cells at zero in every frame (e.g. Nov, cell 30) cannot be z-scored
    [trials,silentCells] = gngRemoveSilentCells(trials);
    if ~isempty(silentCells)
        fprintf('  removed silent cell(s): %s\n',num2str(silentCells))
    end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    % z-scores, baseline-subtracts and cuts the trials around the nose-poke entry
    [~,firingRates,firingRatesAverage,trialNum,ind_ee] = gngPreProcess(trials,0,lemCfg.window);
    trials(ind_ee) = [];

    % full model (all five event blocks) and reduced models (one event out) %%%%%%%%%%%%%
    lem = [];
    [lem.K,task_Event] = gngRegression(firingRates,trials,trialNum,[],0);
    for iev = lemCfg.events
        lem.(['K_' evRefs{iev}]) = gngRegression(firingRates,trials,trialNum,iev,0);
    end

    % same models fitted on shuffled data (null distribution) %%%%%%%%%%%%%%%%%%%%%%%%%%%
    for ishuff = 1:nShuff
        fprintf('shuffle %i\n',ishuff)
        lem.K_shuf(:,:,:,ishuff) = gngRegression(firingRates,trials,trialNum,[],1);
        for iev = lemCfg.events
            lem.(['K_' evRefs{iev} '_shuf'])(:,:,:,ishuff) = ...
                gngRegression(firingRates,trials,trialNum,iev,1);
        end
    end

    % partial F statistics (true and shuffled) and responsive cells %%%%%%%%%%%%%%%%%%%%%%
    for iev = lemCfg.events
        ref = evRefs{iev};
        [lem.(['F_' ref]),lem.(['F_' ref '_shuf'])] = gngValidateRegression(lem.K,lem.(['K_' ref]), ...
            lem.K_shuf,lem.(['K_' ref '_shuf']),firingRates,trialNum,iev,trials);
        lem.(['n_cells_' ref]) = FindCells(lem.(['F_' ref]),lem.(['F_' ref '_shuf']),lem.K,1,'no');
    end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    if saveFlag
        if strcmp(rule,'omission')
            dotPos    = strfind(lemFiles(ifile).name,'.');
            sessionId = str2double(lemFiles(ifile).name(dotPos(end) - 1)); % trials_o<id>.mat
            saveName  = sprintf(lemCfg.saveName,sessionId,ratName);
        else
            saveName  = lemCfg.saveName;
        end
        lem.rat_name           = ratName;
        lem.silentCells        = silentCells;   % removed before z-scoring (original numbering)
        lem.trials             = trials;
        lem.firingRates        = firingRates;
        lem.firingRatesAverage = firingRatesAverage;
        lem.task_Event         = task_Event;
        save(fullfile(lemFiles(ifile).folder,saveName),'-struct','lem','-v7.3')
    end
    clear lem
end
