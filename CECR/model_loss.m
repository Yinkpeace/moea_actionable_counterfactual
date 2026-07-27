function [prob] = model_loss(x, y_desire, model)
    try
        % Try standard classifier with probability output
        [~, score] = predict(model, x);
        prob = score(:, (1 - y_desire) + 1);  % Get probability for opposite class

    catch
        % If predict() fails, assume it's an ANN
        try
            raw_output = model(x');  % For ANN: raw_output is [2 × N] matrix
            prob = raw_output((1 - y_desire) + 1);  % Probability of opposite class
        catch innerErr
            [~,score] = RVFL_predict(x,y_desire,model);
            prob = score(:, (1 - y_desire) + 1);  % Get probability for opposite class
        end
    end
end
