function [trials,silentCells] = gngRemoveSilentCells(trials)
% [trials,silentCells] = gngRemoveSilentCells(trials)
%
% Removes cells whose denoised trace (C) is zero in every frame of every trial.
% Such cells cannot be z-scored (std = 0 gives NaN) and would still count in
% the total number of cells. Known case: cell 30 of Nov in the DRO sessions.
%
% Inputs:
%   trials: trial structure with fields C, Craw and (optionally) S, each [nCells x nFrames]
%
% Outputs:
%   trials: same structure without the silent cells
%   silentCells: indices of the removed cells (in the original numbering)

silentCells = find(all([trials.C] == 0,2))';
if isempty(silentCells)
    return
end

cellFields = intersect({'C','Craw','S'},fieldnames(trials));
for itrial = 1:length(trials)
    for ifield = 1:length(cellFields)
        trials(itrial).(cellFields{ifield})(silentCells,:) = [];
    end
end
