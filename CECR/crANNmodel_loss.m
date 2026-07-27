function [prob] = crANNmodel_loss(x,y_desire)
persistent ANNModel

if isempty(ANNModel)
    load ANNModel.mat
end

[~, score] = ANNModel.predictFcn(x);

prob = 1 - score(:,y_desire+1);

end