
function cfg = gngConfig

% cfg = gngConfig creates the main configuration structure of the
% calcum imaging, Go/No-go project. 
%
% Inputs (none)
%
% Outputs
%   cfg [struct] containing the following fields:
%
%     - file: with all the main project folders. It contains:
%         .root: main project folder
%         .analysis: Data_analysis folder
%         .process: pre-processed data
%         .support: support files as file lists, etc.
%         .collection: Data_collection folder
%         .dread: dread data folder
%         .miniscope: calcium data folder
%         .methods: Methods_and_materials folder
%         .raw: Raw calcium data folder
%
%     - med: with the behavioral configuration. It contains:
%         .np_hold: nose-poke hold requirement to have a correct NoGo trial in seconds [struct]
%           .rat_label: rat name [string]
%           .01: seconds to hold during omission 1 sessions [double]
%           .02: seconds to hold during omission 2 sessions [double]

% Sergio Conde-Ocazionez, 2023. NIN, Willuhn's Lab.

%%
% files configuration %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cfg.folder.root           = '\\vs03\VS03-NandB-3\Sergio\miniscope_rat_gonogo';  % project's root folder

cfg.folder.analysis       = fullfile(cfg.folder.root,'Data_analysis');
cfg.folder.collection     = fullfile(cfg.folder.root,'Data_collection');
cfg.folder.methods        = fullfile(cfg.folder.root,'Methods_and_materials');

cfg.folder.process        = fullfile(cfg.folder.analysis,'processed');            % data's preprocessed folder
cfg.folder.support        = fullfile(cfg.folder.analysis,'support');              % data's support files folder

cfg.folder.dreadd         = fullfile(cfg.folder.collection,'DREADD');             % DREADD experiments
cfg.folder.miniscope      = fullfile(cfg.folder.collection,'Miniscope');          % Calcium experiments

cfg.folder.raw            = fullfile(cfg.folder.miniscope,'Calcium');             % data's raw matlab files folder
cfg.folder.publications   = fullfile(cfg.folder.root,'Publications');             % data's raw matlab files folder

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Pre-processed data folder and files organization

cfg.data.mainPath = cfg.folder.process;
cfg.data.levelName = {'area','rat'};
cfg.data.folderCode = {'*L','*'};
cfg.data.fileCode = {'trials.mat'};

%% Linear encoding model (gngLinearModel) %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% One configuration per task rule. gngLinearModel picks one with its 'rule' variable.
%   fileCode: trial file name pattern (passed to projectFiles)
%   window: frames [before after] the nose-poke entry kept for each trial (15 fps)
%   events: indices of the events tested (1 npentry, 2 go/DRO tone, 3 no-go tone,
%           4 reward, 5 lever press). The full model always has all five event
%           blocks; in DRO sessions the lever-press block is empty (no presses in
%           correct trials), so event 5 is not tested.
%   minFrames: trials shorter than this are removed before preprocessing ([] = no filter)
%   excludeRats: rats left out of this rule
%   saveName: output file name (sprintf pattern; omission: session id and rat name)
cfg.lem.nShuffles = 300;

cfg.lem.regular.fileCode    = 'trials.mat';
cfg.lem.regular.window      = [29 60];
cfg.lem.regular.events      = 1:5;
cfg.lem.regular.minFrames   = [];
cfg.lem.regular.excludeRats = {};
cfg.lem.regular.saveName    = 'lem_nogo1.mat';

cfg.lem.omission.fileCode    = 'trials_o*.mat';
cfg.lem.omission.window      = [29 63];   % 3 extra frames to include reward in DRO trials
cfg.lem.omission.events      = 1:4;
cfg.lem.omission.minFrames   = 93;
cfg.lem.omission.excludeRats = {'Sep'};   % excluded because of low performance
cfg.lem.omission.saveName    = 'lem_o%i_%s.mat';

% rat/rule-specific peculiarities of the trial files
%   trialsVar: name of the variable holding the trials struct (default 'trials')
%   dropPressTrials: remove trials with any lever press
cfg.lem.ratFix(1).rat             = 'Pipa';
cfg.lem.ratFix(1).rule            = 'omission';
cfg.lem.ratFix(1).trialsVar       = 'FV_trials';
cfg.lem.ratFix(1).dropPressTrials = true;

%%
% Behavioral MedPC config
cfg.med.np_hold(1).rat_label = 'Bilu';
cfg.med.np_hold(1).o1         = 3;
cfg.med.np_hold(1).o2         = 3;

cfg.med.np_hold(2).rat_label = 'July';
cfg.med.np_hold(2).o1         = 2.75;
cfg.med.np_hold(2).o2         = 2.75;

cfg.med.np_hold(3).rat_label = 'Nov';
cfg.med.np_hold(3).o1         = 3;
cfg.med.np_hold(3).o2         = 3;

cfg.med.np_hold(4).rat_label = 'Rafa';
cfg.med.np_hold(4).o1         = 3;
cfg.med.np_hold(4).o2         = 3;

cfg.med.np_hold(5).rat_label = 'Sep';
cfg.med.np_hold(5).o1         = 3;
cfg.med.np_hold(5).o2         = 3;

cfg.med.np_hold(6).rat_label = 'Aug';
cfg.med.np_hold(6).o1         = 3;
cfg.med.np_hold(6).o2         = 3;

cfg.med.np_hold(7).rat_label = 'May';
cfg.med.np_hold(7).o1         = 2.25;
cfg.med.np_hold(7).o2         = 2.25;

cfg.med.np_hold(8).rat_label = 'Pipa';
cfg.med.np_hold(8).o1         = 2.5;
cfg.med.np_hold(8).o2         = 2.5;

cfg.med.np_hold(9).rat_label = 'Tati';
cfg.med.np_hold(9).o1         = 3;
cfg.med.np_hold(9).o2         = 3;

% Analysis %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cfg.analysis.trial_label  = {'nogo','go'};
cfg.analysis.rule         = {'regular','omission'};
cfg.analysis.cmp_type     = {'task','notask','all'};

cfg.analysis.trial_id   = [1 0]; % this is intended to match the nogo field in the trials struct where Go = 0 and NoGo = 1;
cfg.analysis.area_label = {'IL','PL'};
cfg.analysis.beh_label  = {'nose-poke','tone-go','tone-nogo','reward','lever-press'};
cfg.analysis.beh_refs   = {'npentry','go','nogo','rew','lp'};
cfg.analysis.fr_rate    = 15;

% Graphics %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cfg.graph.colors.area   = {[76 0 153]./255,[255 153 51]./255};
cfg.graph.colors.task   = {[208 2 2]./255;[42 179 75]./255};  % task colors
cfg.graph.trial_label   = {'No-go','Go'};

%------------------------------------------------%

