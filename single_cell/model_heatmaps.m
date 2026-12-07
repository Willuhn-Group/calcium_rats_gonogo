clear; clc
gng = gonogo_mainconfig;
% load(fullfile(gng.file.process,'lem_results.mat'))
load(fullfile(gng.file.support,'regular_trials.mat'))
% tr_label  = fieldnames(lem);
 
%%
clc; clear heat_map
for iarea = 1:2
    % area_files  = pick_files(lem.regular,'area_id',iarea);
    area_files  = pick_files(regular_trials,'area_id',iarea);
    npentry_fr  = [];
    nogo_fr     = [];
    go_fr       = [];
    lp_fr       = [];
    rew_fr      = [];

    for ifile = 1:length(area_files)
        clear trials


        load(fullfile(area_files(ifile).folder,area_files(ifile).name))
        empty_rew = cellfun(@isempty,{trials.rewardframe});
        trials(empty_rew) = [];
        [~,firingRates,firingRatesAverage,trialNum,ind_ee] = DataPreProcessTest(trials,0,1,[29 72]); 
        
        % load(fullfile(area_files(ifile).folder,area_files(ifile).name),'firingRatesAverage','trials','firingRates');

        % Calculate firing rates aligned to task events.

        tmp_npentry_fr(:,:,1) = squeeze(firingRatesAverage(:,1,1,15:60));
        tmp_npentry_fr(:,:,2) = squeeze(firingRatesAverage(:,2,1,15:60));
        npentry_fr = [npentry_fr;squeeze(nanmean(tmp_npentry_fr,3))];
        go_fr = [go_fr;squeeze(firingRatesAverage(:,2,1,22:67))];
        nogo_fr = [nogo_fr;squeeze(firingRatesAverage(:,1,1,22:67))];

        nogo = [trials.nogo;];
        rew = [trials.reward;];
        go = trials(find(nogo==0 & rew==1));
        for itrace = 1:length(go)
            lpress(itrace) = go(itrace).lpressframe(1) - go(itrace).nosepokeentryframe + 29;
            if lpress(itrace)<69
                tmp_lp_fr(:,:,itrace) = firingRates(:,2,1,lpress(itrace)-15:lpress(itrace)+22,itrace);
                rewframe_g(itrace) = go(itrace).rewardframe - go(itrace).nosepokeentryframe + 29;
                % tmp_rew_fr_g(:,:,itrace) = firingRates(:,2,1,rewframe_g(itrace)-15:rewframe_g(itrace)+7);
                tmp_rew_fr_g(:,:,itrace) = firingRates(:,2,1,rewframe_g(itrace)-15:rewframe_g(itrace)+14);
            else
                continue;
            end
        end
        lp_fr = [lp_fr; squeeze(nanmean(tmp_lp_fr,3))];
        nogo_corr = trials(find(rew==1 & nogo==1));
        for itrace = 1:length(nogo_corr)
            rewframe(itrace) = nogo_corr(itrace).rewardframe - nogo_corr(itrace).nosepokeentryframe + 29;
            % tmp_rew_fr_ng(:,:,itrace) = firingRates(:,1,1,rewframe(itrace)-15:rewframe(itrace)+7,itrace);
            tmp_rew_fr_ng(:,:,itrace) = firingRates(:,1,1,rewframe(itrace)-15:rewframe(itrace)+14,itrace);
        end
        rew_fr = [rew_fr; squeeze(nanmean(cat(3,tmp_rew_fr_g,tmp_rew_fr_ng),3))];
        tmp_npentry_fr=[];tmp_lp_fr=[];tmp_rew_fr_ng=[];tmp_rew_fr_g=[];lpress=[];rewframe_g=[];rewframe =[];
    end
    
    for itrace = 1:size(npentry_fr,1)
        [~,ind_max(itrace)] = max(npentry_fr(itrace,:));
    end
    % ordering the cells based on the peaks in firing rate of npentry. 
    [~,cell_order] = sort(ind_max,'ascend');


    heat_map.(gng.analysis.area_label{iarea}).npentry = npentry_fr(cell_order,:);
    heat_map.(gng.analysis.area_label{iarea}).nogo    = nogo_fr(cell_order,:);
    heat_map.(gng.analysis.area_label{iarea}).go      = go_fr(cell_order,:);
    heat_map.(gng.analysis.area_label{iarea}).lp      = lp_fr(cell_order,:);
    heat_map.(gng.analysis.area_label{iarea}).rew     = rew_fr(cell_order,:);
end

% save(fullfile(gng.file.publications,'/paper/figure_1/data/','heat_map.mat'),'heat_map') 


%%

