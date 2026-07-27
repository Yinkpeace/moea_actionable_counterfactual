function Offspring = OperatorFEP_MB(Problem, Population)
    % OperatorFEP_MB - FEP with mutation on a subset of dimensions.
    %
    % Off = OperatorFEP_MB(Pro, P, myDict) performs fast evolutionary
    % programming (FEP), but mutates only a subset of dimensions for each 
    % individual. The subset is determined by a provided dictionary `myDict`. 
    % P is an array of SOLUTION objects, and Off is an array of SOLUTION objects.

    %% Parameter setting
    PopulationDec = Population.decs;         % Decision variables of the population
    [N, D] = size(PopulationDec);            % Population size (N) and dimension (D)
    PopulationEta = Population.adds(rand(N, D)); % Strategy parameters (step sizes)
    myDict = Problem.parameter.MB ;
    
    % Learning rates
    tau = 1 / sqrt(2 * sqrt(D));
    tau1 = 1 / sqrt(2 * D);
    
    % Random variables for mutation
    GaussianRand = repmat(randn(N, 1), 1, D);   % Global Gaussian perturbation
    GaussianRandj = randn(N, D);                % Local Gaussian perturbation
    CauchyRandj = trnd(1, N, D);                % Cauchy random variables for mutation

    %% Mutation on a subset of dimensions
    OffDec = PopulationDec;  % Initialize offspring decision variables
    OffEta = PopulationEta;  % Initialize offspring step sizes

    for i = 1:N
        % Select dimensions to mutate based on `myDict`
        keys = cell2mat(myDict.keys);           % Available keys in myDict
        selectedKey = keys(randi(length(keys))); % Randomly select a key
        dimensionsToMutate = myDict(selectedKey); % Get dimensions for the selected key
        
        % Mutate only the selected dimensions
        OffDec(i, dimensionsToMutate) = PopulationDec(i, dimensionsToMutate) + ...
                                        PopulationEta(i, dimensionsToMutate) .* ...
                                        CauchyRandj(i, dimensionsToMutate);

        OffEta(i, dimensionsToMutate) = PopulationEta(i, dimensionsToMutate) .* ...
                                        exp(tau1 * GaussianRand(i, 1) + ...
                                            tau * GaussianRandj(i, dimensionsToMutate));
    end

    %% Evaluate offspring
    Offspring = Problem.Evaluation(OffDec, OffEta);
end
