function [F,F_shuf,p_true,p_shuf] = gngValidateRegression(K,K_npentry,K_shuf,K_npentry_shuf,firingRates,trialNum,event,trials)

max_frames = size(firingRates,4);
[task_Event1] = buildEventMatrix(trials,[],max_frames);
[task_Event2] = buildEventMatrix(trials,event,max_frames);

ind_del=[];
for i_check = 1:length(task_Event2)
    if size(task_Event2(i_check).val,1) < max_frames*(5-length(event)) || (size(task_Event1(i_check).val,1) < max_frames*5)
        ind_del = [ind_del i_check];
    end
end
task_Event1(ind_del) = [];
task_Event2(ind_del) = [];

for i_cell = 1:size(K,1)

    tmp_k = squeeze(mean(K(i_cell,:,:),2));
    tmp_k_npentry = squeeze(mean(K_npentry(i_cell,:,:),2));

    tmp_cell = squeeze(firingRates(i_cell,2,1,:,1:trialNum(1,2,1)));
    tmp_cell = [tmp_cell squeeze(firingRates(i_cell,1,1,:,1:trialNum(1,1,1)))];
    tmp_cell(:,ind_del) = [];

    cell1 = [];
    for i_train = 1:size(tmp_cell,2)
        cell1 = [cell1; tmp_cell(:,i_train)];
    end

    X = [task_Event1.val;];
    X2 = [task_Event2.val];
    pred_y = tmp_k(1:end-1)'*X + tmp_k(end);
    pred_y2 = tmp_k_npentry(1:end-1)'*X2 + tmp_k_npentry(end);
    RSS1 = (cell1 - pred_y')'*(cell1 - pred_y');
    RSS2 = (cell1 - pred_y2')'*(cell1 - pred_y2');
    p2_1 = length(event);
    n_p2 = length(cell1) - 5;
    F1 = (RSS2-RSS1)/p2_1;
    F2 = RSS1/n_p2;
    F(i_cell) = F1/F2;
    p_true(i_cell) = 1-fcdf(F(i_cell),p2_1,n_p2);

    for i_shuf = 1:size(K_shuf,4)
        tmp_k_shuf = squeeze(mean(K_shuf(i_cell,:,:,i_shuf),2));
        tmp_k_npentry_shuf = squeeze(mean(K_npentry_shuf(i_cell,:,:,i_shuf),2));
        pred_y_shuf = tmp_k_shuf(1:end-1)'*X + tmp_k_shuf(end);
        pred_y_shuf2 = tmp_k_npentry_shuf(1:end-1)'*X2 + tmp_k_npentry_shuf(end);
        RSS1_shuf = (cell1 - pred_y_shuf')'*(cell1 - pred_y_shuf');
        RSS2_shuf= (cell1 - pred_y_shuf2')'*(cell1 - pred_y_shuf2');
        p2_1 = length(event);
        n_p2 = length(cell1) - 5;
        F1_shuf = (RSS2_shuf-RSS1_shuf)/p2_1;
        F2_shuf = RSS1_shuf/n_p2;
        F_shuf(i_cell,i_shuf) = F1_shuf/F2_shuf;
        p_shuf(i_cell,i_shuf) = 1-fcdf(F_shuf(i_cell,i_shuf),p2_1,n_p2);
    end

end