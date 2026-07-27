function [pop] = repairCR(pop,X_current,immutable_column_indexes,...
    integer_columns,max_changed_vars)


for k = 1:size(pop,1)
    x = pop(k,:);
    x(:,immutable_column_indexes) = X_current(:,immutable_column_indexes);

    % Rounding integer columns
    rounded_value = round(x(:,integer_columns));
    x(:,integer_columns) = rounded_value;
    
    % Checking the constraint g1
    diff = X_current - x;

    % Checking if more variables than needed were changed
    modifiable_columns = setdiff(1:size(X_current,2), [find(diff == 0), immutable_column_indexes]);
    vars_to_equal = nnz(diff) - max_changed_vars;
    
    % modifiable_columns = setdiff(1:size(X_current, 2), [find(all(diff == 0, 1)), immutable_column_indexes]);

    if vars_to_equal > 0
        indexes_to_equal = randsample(modifiable_columns, vars_to_equal);
        x(:,indexes_to_equal) = X_current(:,indexes_to_equal);
    end

    % Assign the repaired individual back to the population
    pop(k,:) = x;

end

end