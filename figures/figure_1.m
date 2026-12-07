clear
gng     = gngConfig;
dataDir = fullfile(gng.folder.publications,'paper','figure_1','data');   % processed data read by this script
load(fullfile(dataDir,'regular_performance.mat'))
load(fullfile(dataDir,'resp_cells.mat'))
load(fullfile(dataDir,'heat_map.mat'))          % made by single_cell/model_heatmaps.m
load(fullfile(dataDir,'gonogo_diff_dur.mat'))
load(fullfile(gng.folder.support,'Magazine_headentry_lat.mat'))   % not yet in dataDir
load(fullfile(dataDir,'react.mat'))

%% Panel C: Go/Nogo performance during regular trials
wfig(1); clf; hold on
set(gcf,'Position',[1400 560 204 252],'Renderer','painters')
for itask = 1:2
    task_perf = strcat(lower(gng.analysis.trial_label{itask}),'_perf');
    % boxchart(itask * ones(1,length(regular_performance)),[regular_performance.(task_perf)],...
    %     'BoxFaceColor',gng.graph.colors.task{itask},...
    %     'MarkerStyle','.',...
    %     'MarkerColor',gng.graph.colors.task{itask});

    mean_perf = mean([regular_performance.(task_perf)]);
    err_perf = std([regular_performance.(task_perf)])/sqrt(length(regular_performance));

    bar(itask,mean_perf,...
        'FaceColor',gng.graph.colors.task{itask},...
        'FaceAlpha',0.45)
    errorbar(itask,mean_perf,err_perf,'.k')

    plot(itask,[regular_performance.(task_perf)]','o',...
        'Color',gng.graph.colors.task{itask},...
        'MarkerFaceColor',gng.graph.colors.task{itask},...
        'MarkerSize',3);
end
hold off
ylim([0 100]); ylabel 'Performance (%)'; 
set(gca,'xtick',1:2,'xticklabels',{'NoGo','Go'},'FontSize',10); 
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','performance.eps'),'epsc')
% writetable(struct2table(regular_performance),fullfile(gng.folder.publications,'/paper/figure_1/','performance.csv'))
%%
wfig(100); clf
set(gcf,"Position",[-1552 650  1141  199],'Renderer','painters')
mean_lp = sum(react.cum_lp,2);

subplot (1,6,2)
hold on
for itask = 1:2
    task_field = lower(gng.analysis.trial_label{itask});
    task_react = react.(task_field);
    mean_react = mean(react.(task_field));
    err_react = std(react.(task_field))/sqrt(length(react.(task_field)));

    bar(itask,mean_react,...
        'FaceColor',gng.graph.colors.task{itask},...
        'FaceAlpha',0.45)
    errorbar(itask,mean_react,err_react,'.k')


    plot(itask,react.(task_field)','o',...
        'Color',gng.graph.colors.task{itask},...
        'MarkerFaceColor',gng.graph.colors.task{itask},...
        'MarkerSize',3);
end
ylim([0 1.5])

subplot (1,6,3)
lp_mean = mean(mean_lp);
lp_err = std(mean_lp)./sqrt(length(mean_lp));
bar(lp_mean,...
        'FaceColor',gng.graph.colors.task{2},...
        'FaceAlpha',0.45)
hold on
errorbar(lp_mean,lp_err,'.k')
plot(1,mean_lp,'o',...
    'MarkerSize',4,...
    'MarkerFaceColor',gng.graph.colors.task{2},...
    'MarkerEdgeColor',gng.graph.colors.task{2})
hold off; box off; axis tight
ylim([0 7]); 
xlim([0.2 1.8])
ylabel 'Lever presses / trial'

data_cfg = [];
data_cfg.ydata = react.cum_lp(:,1:end - 1);
full_x = linspace(0,1,size(data_cfg.ydata,2) + 1);
data_cfg.xdata = full_x(1:end - 1);
data_cfg.color = gng.graph.colors.task{2};
subplot(1,6,4:5)
avgErrorShade(data_cfg);
box off; 
xlabel 'Relative lever press time (s)' 
ylabel 'Lever presses (%)'
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','gen_beh.eps'),'epsc')

[~,p,~,stats] = ttest(react.go,react.nogo);
d_diff = react.go - react.nogo;
cohens_d = mean(d_diff) / std(d_diff)

%% Latency to the magazine head entry
wfig(123); clf; hold on
task_labels = fieldnames(results);
set(gcf,'Position',[1400 560 204 252],'Renderer','painters')
task_data = nan(length(results),2);
for itask = 1:2
    % task_perf = strcat(lower(gng.analysis.trial_label{itask}),'_perf');
    % boxchart(itask * ones(1,length(regular_performance)),[regular_performance.(task_perf)],...
    %     'BoxFaceColor',gng.graph.colors.task{itask},...
    %     'MarkerStyle','.',...
    %     'MarkerColor',gng.graph.colors.task{itask});

    mean_perf = mean([results.(task_labels{itask+2})]);
    err_perf = std([results.(task_labels{itask+2})])/sqrt(length(results));

    task_data(:,itask) = [results.(task_labels{itask+2})]';

    bar(itask,mean_perf,...
        'FaceColor',gng.graph.colors.task{itask},...
        'FaceAlpha',0.45)
    errorbar(itask,mean_perf,err_perf,'.k')

    plot(itask,[results.(task_labels{itask+2})]','o',...
        'Color',gng.graph.colors.task{itask},...
        'MarkerFaceColor',gng.graph.colors.task{itask},...
        'MarkerSize',3);
end
hold off
ylim([0 2.5]); ylabel 'Latency (s)'; 
set(gca,'xtick',1:2,'xticklabels',{'NoGo','Go'},'FontSize',10); 
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','latency_rew.eps'),'epsc')
% writetable(struct2table(regular_performance),fullfile(gng.folder.publications,'/paper/figure_1/','performance.csv'))

[~,p,~,stats] = ttest(task_data(:,1),task_data(:,2));
d_diff = diff(task_data,[],2);
cohens_d = mean(d_diff) / std(d_diff);
%%

wfig(11); clf; 
% set(gcf,"Position",[1147 501 614 335],"Renderer","painters")
 alpha = 0.5;

subplot 211
bar(1:3:13,resp_cells.var_means(1:3:13),...
    'BarWidth',0.3,...
    'EdgeColor',gng.graph.colors.area{1},...
    'EdgeAlpha',alpha,...
    'FaceColor',gng.graph.colors.area{1},...
    'FaceAlpha',alpha)
hold on
bar(2:3:14,resp_cells.var_means(2:3:14),...
    'BarWidth',0.3,...
    'EdgeColor',gng.graph.colors.area{2},...
    'EdgeAlpha',alpha,...
    'FaceColor',gng.graph.colors.area{2},...
    'FaceAlpha',alpha)

errorbar(1:3:13,resp_cells.var_means(1:3:13),resp_cells.var_std(1:3:13),...
    '.','Color',gng.graph.colors.area{1})
errorbar(2:3:14,resp_cells.var_means(2:3:14),resp_cells.var_std(2:3:14),...
    '.','Color',gng.graph.colors.area{2})
plot([0 15],[10 10],'--','color',0.65 * ones(1,3));
plot([0 15],[50 50],'--','color',0.65 * ones(1,3));
hold off; box off; xlim([0 15])
set(gca,'xtick',[1.5 4. 7.5 10.5 13.5],...
    'XTickLabel',gng.analysis.beh_label([1:3 5 4]),...
    'YTick',20:20:100,'FontSize',11)
% ylabel('Total Responsive Cells (%)','FontSize',11)
legend({'IL','PL'},'Location','northwest','Box','off')
ylim([0 100])

mean_val = resp_cells.exc.mean_val;
err_val = resp_cells.exc.err_val;

subplot 212
bar(1:3:13,mean_val(1:2:10),...
    'BarWidth',0.3,...
    'EdgeColor',gng.graph.colors.area{1},...
    'EdgeAlpha',alpha,...
    'FaceColor',gng.graph.colors.area{1},...
    'FaceAlpha',alpha)
hold on
bar(2:3:14,mean_val(2:2:10),...
    'BarWidth',0.3,...
    'EdgeColor',gng.graph.colors.area{2},...
    'EdgeAlpha',alpha,...
    'FaceColor',gng.graph.colors.area{2},...
    'FaceAlpha',alpha)
errorbar(1:3:13,mean_val(1:2:10),err_val(1:2:10),'.',...
    'Color',gng.graph.colors.area{1})
errorbar(2:3:14,mean_val(2:2:10),err_val(2:2:10),'.',...
    'Color',gng.graph.colors.area{2})
plot([0 15],[10 10],'--','color',0.65 * ones(1,3));
plot([0 15],[50 50],'--','color',0.65 * ones(1,3));
hold off; box off; xlim([0 15])
set(gca,'xtick',[1.5 4. 7.5 10.5 13.5],...
    'XTickLabel',gng.analysis.beh_label([1:3 5 4]),...
    'YTick',5:5:25,'FontSize',11)
% ylabel('% Exclusive Responsive Cells (%)','FontSize',11)
ylim([0 25])

% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','tot_exc_resp_cells.eps'),'epsc')
%%
gray_level = 0.6;
wfig(124); clf
set(gcf,"Position",[680 581 120 297],"Renderer","painters")

plot(1.02,diff_dur.gonogo(diff_dur.area_id == 1),'o',...
    'MarkerEdgeColor',gray_level * ones(1,3),...
    'MarkerFaceColor',gray_level * ones(1,3),...
    'MarkerSize',4)
hold on
plot(0.98,diff_dur.gonogo(diff_dur.area_id == 2),'o',...
    'MarkerEdgeColor',gray_level * ones(1,3),...
    'MarkerFaceColor',gray_level * ones(1,3),...
    'MarkerSize',4)
boxplot(diff_dur.gonogo,'Colors','k')

hold off; 
ylim([-1 1])
box off; 
set(gca,'XTick','')
ylabel('\Delta duration (s)','FontSize',11)
xlim([0.9 1.08])
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','diff_duration.eps'),'epsc')
%%
tab_data = cat(2,diff_dur.area_id',diff_dur.go',diff_dur.nogo',diff_dur.gonogo');
diff_dur_tab = array2table(tab_data,'VariableNames',{'area_id','go','nogo','gonogo'});
% writetable(diff_dur_tab,fullfile(gng.folder.publications,'/paper/figure_1/data','diff_dur_tab.csv'))

%% Number of responsive cells to each behavioral epoch

wfig(12); clf
set(gcf,"Position",[-1847 678 1597 289],"Renderer","painters")
isp = 1;
for ibar = 1:3:13
    subplot(1,5,isp)
    bar(1,resp_cells.var_means(ibar),'BarWidth',0.8,'FaceColor',gng.graph.colors.area{1},'FaceAlpha',0.6)
    hold on
    bar(2,resp_cells.var_means(ibar+1),'BarWidth',0.8,'FaceColor',gng.graph.colors.area{2},'FaceAlpha',0.6)
    errorbar(1,resp_cells.var_means(ibar),resp_cells.var_std(ibar),'.k')
    errorbar(2,resp_cells.var_means(ibar+1),resp_cells.var_std(ibar+1),'.k')
    box off;
    set(gca,'xtick','','FontSize',12)

    plot([0 3],[10 10],'--','color',0.65 * ones(1,3));
    plot([0 3],[50 50],'--','color',0.65 * ones(1,3));
   
    if isp == 1
        ylabel '% responsive cells'
        legend({'IL','PL'},'Location','northwest','Box','off','FontSize',12)
    else
        set(gca,'YColor','w')
    end
    ylim([0 100])
    isp = isp + 1;
end
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','responsive_cells.eps'),'epsc')

%% Panel i: calcium activity heatmaps (data from single_cell/model_heatmaps.m)

evOrder = {'npentry','go','nogo','lp','rew'};
evLines = [-8 8] / gng.analysis.fr_rate;   % dashed lines kept from the previous version (s)
wfig(13); clf; isp = 1;
% set(gcf,"Position",[-1847 63 1597 531],"Renderer","painters")
for iarea = 2:-1:1
    area_ref = gng.analysis.area_label{iarea};
    for iev = 1:length(evOrder)
        subplot(2,5,isp);
        ev_data = heat_map.(area_ref).(evOrder{iev});
        imagesc(heat_map.time,1:size(ev_data,1),ev_data,[-1 1]); colormap(zissou2)
        set(gca,'FontSize',12,'XTick',[-1 0 1])
        hold on; box off
        xline(0,'--','Color',0.35 * ones(1,3),'LineWidth',2)
        xline(evLines,'--','Color',0.35 * ones(1,3),'LineWidth',2)
        hold off
        if ~ismember(isp,[1 6])
            set(gca,'YColor','w')
        else
            ylabel 'Cell ID'
        end
        isp = isp + 1;
        xlabel 'Time (s)'
        % colorbar
    end
end
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','heatmaps.eps'),'epsc')
% saveas(gcf,fullfile(gng.folder.publications,'/paper/figure_1/','heatmaps.jpeg'))
