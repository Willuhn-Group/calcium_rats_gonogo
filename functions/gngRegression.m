function [K,task_event]= gngRegression(firingRates,trials,trialNum,event,shuf_flag)


% reg = []; shuf_flag = 1; % this is to test and debbuging

% function [K,task_Event]= Regression2test(firingRates,trials,trialNum,reg,shuf_flag)
%
% Regression2test does a linear regression to model the calcium signal in
% firingRates varable as linear combinations of behavioral epochs. The frames on which theses epochs happened
% are configured for every trials in the task_Event structure. 

n_neurons    = size(firingRates,1);
max_frames   = size(firingRates,4);
[task_event] = buildEventMatrix(trials,event,max_frames); 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% this checks for trials with insufficient number of frames. All
% task_Events entries must have size [nframes * nepochs] X nframes, 
% and nepochs is either 5 (full model) or 4 (taking one epoch out)   
ind_del = [];
for i_check = 1:length(task_event) % loop across trials
    if size(task_event(i_check).val,1) < max_frames*(5-length(event))
        ind_del = cat(2,ind_del, i_check);
    end
end
task_event(ind_del)=[];
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% defines number of trials used for regression and cross-validation
CV0 = cvpartition(1:length(task_event),'k',5); 
for icross = 1:5
    c(:,icross) = test(CV0,icross); 
end
% each column in c defines the trial to be used in regression/test
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% stores the regression coefficients (betas), including the b0 (constant term)
K = nan(n_neurons, 5, size(task_event(1).val,1) + 1);

for icell = 1:n_neurons % for each cell (calcium trace)

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % concatenates the go and nogo trials (Go first: must match the trial
    % order of buildEventMatrix). tmp_cell = [nframes x ntrials]
    tmp_cell = squeeze(firingRates(icell,2,1,:,1:trialNum(1,2,1)));
    tmp_cell = [tmp_cell squeeze(firingRates(icell,1,1,:,1:trialNum(1,1,1)))];
    tmp_cell(:,ind_del) = [];
    % eliminates the trials that were previously identified as short
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    for icross = 1:5
        train_t = setdiff(1:size(tmp_cell,2),find(c(:,icross))); % select regression trials 
        train_y = tmp_cell(:,train_t);
        train_x = task_event(train_t);
        cell1   = [];
        for i_train = 1:length(train_t)
            cell1 = [cell1; train_y(:,i_train)];
        end
        X = [train_x.val;];
        X = [X; ones(1,size(X,2))];
        if shuf_flag
            cell1 = cell1(randsample(length(cell1),length(cell1)));
        end
        K(icell,icross,:) = lscov(X',cell1);
    end
end

