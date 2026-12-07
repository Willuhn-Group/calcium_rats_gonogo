function [dpca_data,firingRates,firingRatesAverage,trialNum,ind_ee] = gngPreProcess(trials,shuf,lim)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This code z-scores, baseline-subtractes and stretches or shrinks the go trials to match the length of the
% nogo trial.
% Input -
% 1) trials - the structure that is of size Ntrials and has fields that
% correspond to different behavioral paramenters.
% 2) shuf - if we want the trial label shuffled. 1 = yes and 0 = no
% Output -
% 1) dpca_data - representation of trials with z-scored, baseline-substracted and streched /shrunk data
% 2) firingRates - Output that dpca needs. 5-d matrix : Ncells x Ncond x
% Noutcome x Nbins x Ntrials. If there are unequal number of trials in
% different conditions, the size of this matrix is the max no of trials
% found in any of the condition. If a condition has lesser number of
% trials, it is padded with NaNs.
% 3) firingRatesAverage - trial averaged firingRates. Therefor 4d matrix.
% 4) trialNum - 3d matrix showing the number of trials for each neuron and
% each condition. Size - Ncells x Ncond x Noutcome.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Removing error trials where the animal did not hold his nose in the poke hole during error trials
ind_ee = [];
for itrial = 1:length(trials)

    % short stay in the hole
    if ~trials(itrial).nogo
        if (trials(itrial).nosepokecueoffframe - trials(itrial).nosepokeentryframe) < 6
            ind_ee = cat(2, ind_ee, itrial);
        end
    end

    % no nose-poke
    if isempty(trials(itrial).nosepokeentryframe)
        ind_ee = cat(2, ind_ee, itrial);
        continue
    end

    % requested window [npentry - lim(1), npentry + lim(2)] outside the trial
    npentry = trials(itrial).nosepokeentryframe;
    if npentry - lim(1) < 1 || npentry + lim(2) > size(trials(itrial).Craw,2)
        ind_ee = cat(2, ind_ee, itrial);
    end
end
ind_ee = unique(ind_ee);
trials(ind_ee) = [];

%% Z-scores

n_neurons = size(trials(1).Craw,1);
n_trials = length(trials);

% Each cell is z-scored by the mean and std of all trials
C_raw = [trials.Craw]; 
C = [trials.C];
z_C_raw = nan(size(C_raw));
z_C = nan(size(C));
for iCell = 1:n_neurons
    m = mean(C_raw(iCell,:));
    st = std(C_raw(iCell,:));
    m_c = mean(C(iCell,:));
    st_c = std(C(iCell,:));
    z_C_raw(iCell,:) = (C_raw(iCell,:) - repmat(m,1,length(C_raw(iCell,:))))./repmat(st,1,length(C_raw(iCell,:)));
    z_C(iCell,:) = (C(iCell,:) - repmat(m_c,1,length(C(iCell,:))))./repmat(st_c,1,length(C(iCell,:)));
end

% cuts back the z-scored data into trials
frameno = cellfun(@(x) size(x,2),{trials.Craw});
frameno = cumsum(frameno);
for itrial = 1:n_trials
    if itrial == 1
        trials(itrial).Craw = z_C_raw(:,1:frameno(itrial));
        trials(itrial).C = z_C(:,1:frameno(itrial));
    else
        trials(itrial).Craw = z_C_raw(:,frameno(itrial-1)+1:frameno(itrial));
        trials(itrial).C = z_C(:,frameno(itrial-1)+1:frameno(itrial));
    end
end

% % Baseline subtracted
for itrial = 1:n_trials
    npentry = trials(itrial).nosepokeentryframe;
    me = mean(trials(itrial).Craw(:,npentry-lim(1):npentry),2);
    me_c = mean(trials(itrial).C(:,npentry-lim(1):npentry),2);
    trials(itrial).Craw = trials(itrial).Craw - repmat(me,1,size(trials(itrial).Craw,2));
    trials(itrial).C = trials(itrial).C - repmat(me_c,1,size(trials(itrial).C,2));
end

% creates dpca_data aligning the data in trials to the nose-poke entrt
% frame and cutting the requested interval in 'lim' function's input
for itrial = 1:n_trials
    idx = trials(itrial).nosepokeentryframe + (-lim(1) : lim(2));
    dpca_data(itrial).C_raw = trials(itrial).C(:, idx);
    dpca_data(itrial).reward = trials(itrial).reward;
    dpca_data(itrial).nogo = trials(itrial).nogo;
end

ind_nogo = [dpca_data.nogo;];
nogo_trials = find(ind_nogo);
go_trials = setdiff(1:length(dpca_data),nogo_trials);
max_trials_condition = max([length(nogo_trials),length(go_trials)]);

% if shuffle mode active, shuffle dpca_data before creating firingRates
dpca_data2 = dpca_data;
if shuf
    new_order = randperm(length(dpca_data));
    for f = 1:length(dpca_data)
        dpca_data(f).C_raw = dpca_data2(new_order(f)).C_raw;
    end
end

% create firingRates output
count = ones(1,4);
id=[1 1;2 1;1 2;2 2]; %   [go x nogo] and [correct x error] dimensions
firingRates = nan(n_neurons,2,2,size(dpca_data(1).C_raw,2),max_trials_condition);
for itrials = 1:n_trials
    if dpca_data(itrials).reward && dpca_data(itrials).nogo
        firingRates(:,id(1,1),id(1,2),:,count(1)) = dpca_data(itrials).C_raw;
        count(1) = count(1)+1;
    elseif dpca_data(itrials).reward && ~dpca_data(itrials).nogo
        firingRates(:,id(2,1),id(2,2),:,count(2)) = dpca_data(itrials).C_raw;
        count(2) = count(2)+1;
    elseif ~dpca_data(itrials).reward && dpca_data(itrials).nogo
        firingRates(:,id(3,1),id(3,2),:,count(3)) = dpca_data(itrials).C_raw;
        count(3) = count(3)+1;
    else
        firingRates(:,id(4,1),id(4,2),:,count(4)) = dpca_data(itrials).C_raw;
        count(4) = count(4) + 1;
    end
end

% number of [go x nogo] and [correct x error] trials
trialNum(1:n_neurons,1,1) = count(1)-1;
trialNum(1:n_neurons,1,2) = count(3)-1;
trialNum(1:n_neurons,2,2) = count(4)-1;
trialNum(1:n_neurons,2,1) = count(2)-1;
firingRatesAverage = mean(firingRates,5,"omitmissing");