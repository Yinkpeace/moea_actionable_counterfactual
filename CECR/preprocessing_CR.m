%preprocessing_CR.m
function [x_current,y_current,nominal_idx, immutable_col_idx,max_change_var,...
            num_idx,cat_idx,upper_bound,lower_bound,MB] = preprocessing_CR()

%% Set up the Import Options and import the data
opts = delimitedTextImportOptions("NumVariables", 21);

% Specify range and delimiter
opts.DataLines = [2, Inf];
opts.Delimiter = ",";

% Specify column names and types
opts.VariableNames = ["existingcheckingstatus", "duration", "credithistory", "purpose", "creditamount", "savings", "employmentlength", "installmentrate", "marriagesex", "otherdebtors", "presentresidencelength", "property", "age", "otherinstallmentplans", "housing", "existingcredits", "job", "peopleliableno", "telephone", "foreignworker", "classification"];
opts.VariableTypes = ["categorical", "double", "categorical", "categorical", "double", "categorical", "categorical", "double", "categorical", "categorical", "double", "categorical", "double", "categorical", "categorical", "double", "categorical", "double", "categorical", "categorical", "double"];

% Specify file level properties
opts.ExtraColumnsRule = "ignore";
opts.EmptyLineRule = "read";

% Specify variable properties
opts = setvaropts(opts, ["existingcheckingstatus", "credithistory", "purpose", "savings", "employmentlength", "marriagesex", ...
    "otherdebtors", "property", "otherinstallmentplans", "housing", "job", "telephone", "foreignworker"], "EmptyFieldRule", "auto");

% Import the data
germancredit = readtable("german_credit.csv", opts);

clear opts
%% Processing Categorical variables
germancredit.existingcheckingstatus = double(germancredit.existingcheckingstatus);
germancredit.credithistory = double(germancredit.credithistory);
germancredit.purpose = double(germancredit.purpose);
germancredit.savings = double(germancredit.savings);
germancredit.employmentlength = double(germancredit.employmentlength);
germancredit.marriagesex = double(germancredit.marriagesex);
germancredit.otherdebtors = double(germancredit.otherdebtors);
germancredit.property = double(germancredit.property);
germancredit.otherinstallmentplans = double(germancredit.otherinstallmentplans);
germancredit.housing = double(germancredit.housing);
germancredit.job = double(germancredit.job);
germancredit.telephone = double(germancredit.telephone);
germancredit.foreignworker = double(germancredit.foreignworker);

%% prepare data
cat_idx = [1,3,4,6,7,9,10,12,14,15,17,19,20];
immutable_col_idx = [9,20];
nominal_idx = 13;


x_data = germancredit(:,1:end-1).Variables;
target = germancredit(:,end).Variables;

num_idx = 1:size(x_data,2);
max_change_var = length(num_idx)/2;

upper_bound = max(x_data);
lower_bound = min(x_data);

numObservations = size(x_data,1);
[idxTrain,idxTest] = trainingPartitions(numObservations,[0.9 0.1]);

x_train = x_data(idxTrain,:);
y_train = target(idxTrain,:);

x_test = x_data(idxTest,:);
y_test = target(idxTest,:);

% Randomly select a point
currentidx = randi(size(x_test,1));

x_current = x_test(currentidx,:);
lower_bound(nominal_idx) = x_current(nominal_idx);

y_current = y_test(currentidx,:);

%% Markov Blanket
key = {1, 4, 12};
value = {
    [1, 3, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19],...
    [4, 3, 6, 7, 8, 10, 11, 13, 16], ...
    [2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]};
MB = containers.Map(key,value);

end