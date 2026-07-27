function [log_likelihood] = plausibility_loss_CR(x)

persistent gprMdl
if isempty(gprMdl)
    load CR_gp_model.mat
end

true_value = 0;

[pred_mean, pred_std] = predict(gprMdl, x);

var = pred_std .^ 2;

% Compute the log-likelihood
log_likelihood = -0.5 * (((true_value - pred_mean) .^ 2) ./ var + log(var) + log(2 * pi));

end