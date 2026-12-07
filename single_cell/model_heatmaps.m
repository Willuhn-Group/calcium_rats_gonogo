%% Fig 1i: trial-averaged activity of every cell aligned to each task event
% Regular (Go/No-go) sessions, correct trials only. Activity is the z-scored,
% baseline-subtracted denoised trace (gngPreProcess). Cells are pooled across
% rats per area and sorted by the time of their peak around nose-poke entry.

clear; clc
saveFlag = false;            % set to true to save heat_map.mat for figure_1

gng      = gngConfig;
win      = [29 72];          % frames before/after nose-poke entry cut by gngPreProcess
evWin    = -15:15;           % frames shown around each event (-1 to +1 s at 15 fps)
npCol    = win(1) + 1;       % column of the nose-poke entry in firingRates
toneCol  = npCol + 7;        % tones start 7 frames after nose-poke entry (as in buildEventMatrix)
evRefs   = {'npentry','go','nogo','lp','rew'};

gng.data.fileCode = {'trials.mat'};
hmFiles = projectFiles(gng.data);

clear heat_map
for iarea = 1:2
    areaRef   = gng.analysis.area_label{iarea};
    areaFiles = hmFiles(strcmp({hmFiles.area},areaRef));
    for iev = 1:length(evRefs)
        heat_map.(areaRef).(evRefs{iev}) = [];
    end

    for ifile = 1:length(areaFiles)
        load(areaFiles(ifile).filePath,'trials')
        trials(cellfun(@isempty,{trials.rewardframe})) = [];   % correct trials only
        trials = gngRemoveSilentCells(trials);

        [~,firingRates,firingRatesAverage,~,ind_ee] = gngPreProcess(trials,0,win);
        trials(ind_ee) = [];   % keeps trials aligned with the last dimension of firingRates
        nFrames = size(firingRates,4);

        % nose-poke entry (mean of No-go and Go) and tone onsets
        npFr   = squeeze(mean(firingRatesAverage(:,:,1,npCol + evWin),2));
        goFr   = squeeze(firingRatesAverage(:,2,1,toneCol + evWin));
        nogoFr = squeeze(firingRatesAverage(:,1,1,toneCol + evWin));

        % lever press (first press) and reward, trial by trial
        isNogo = [trials.nogo];
        isRew  = [trials.reward] == 1;
        lpFr   = eventAligned(firingRates,2,trials(~isNogo & isRew),'lpressframe',evWin,win,nFrames);
        rewGo  = eventAligned(firingRates,2,trials(~isNogo & isRew),'rewardframe',evWin,win,nFrames);
        rewNg  = eventAligned(firingRates,1,trials(isNogo & isRew),'rewardframe',evWin,win,nFrames);
        rewFr  = mean(cat(3,rewGo,rewNg),3,'omitmissing');
        lpFr   = mean(lpFr,3,'omitmissing');

        heat_map.(areaRef).npentry = cat(1,heat_map.(areaRef).npentry,npFr);
        heat_map.(areaRef).go      = cat(1,heat_map.(areaRef).go,goFr);
        heat_map.(areaRef).nogo    = cat(1,heat_map.(areaRef).nogo,nogoFr);
        heat_map.(areaRef).lp      = cat(1,heat_map.(areaRef).lp,lpFr);
        heat_map.(areaRef).rew     = cat(1,heat_map.(areaRef).rew,rewFr);
    end

    % order the cells by the time of their peak around nose-poke entry
    [~,peakFrame]  = max(heat_map.(areaRef).npentry,[],2);
    [~,cellOrder]  = sort(peakFrame,'ascend');
    for iev = 1:length(evRefs)
        heat_map.(areaRef).(evRefs{iev}) = heat_map.(areaRef).(evRefs{iev})(cellOrder,:);
    end
end
heat_map.time = evWin / gng.analysis.fr_rate;   % s, 0 = event

if saveFlag
    save(fullfile(gng.folder.publications,'paper','figure_1','data','heat_map.mat'),'heat_map')
end

%% local functions
function evFr = eventAligned(firingRates,cond,evTrials,evField,evWin,win,nFrames)
% Cuts the correct trials of condition 'cond' (1 No-go, 2 Go) around the first
% frame of 'evField'. Trials whose window falls outside the cut are left as NaN.
% evTrials must be in the same order as the trials in firingRates(:,cond,1,:,:).
evFr = nan(size(firingRates,1),length(evWin),length(evTrials));
for itrial = 1:length(evTrials)
    evFrame = evTrials(itrial).(evField);
    if isempty(evFrame)
        continue
    end
    evCol = evFrame(1) - evTrials(itrial).nosepokeentryframe + win(1) + 1;
    if evCol + evWin(1) >= 1 && evCol + evWin(end) <= nFrames
        evFr(:,:,itrial) = reshape(firingRates(:,cond,1,evCol + evWin,itrial),size(evFr,1),[]);
    end
end
end
