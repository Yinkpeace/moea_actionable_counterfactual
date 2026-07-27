classdef ISDEplusFP < ALGORITHM
% <multi> <real/binary/permutation> <constrained/none>
% Nondominated sorting genetic algorithm II

%------------------------------- Reference --------------------------------
% Adedigba, A. P., Ajani, O. S., & Mallipeddi, R. (2026). 
% Actionable counterfactual explanation generation via multi-objective 
% optimization. Engineering Applications of Artificial Intelligence, 
% 174, 114355.
%------------------------------- Copyright --------------------------------
% Copyright (c) 2021 BIMK Group. You are free to use the PlatEMO for
% research purposes. All publications which use this platform or any code
% in the platform should acknowledge the use of "PlatEMO" and reference "Ye
% Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin, PlatEMO: A MATLAB platform
% for evolutionary multi-objective optimization [educational forum], IEEE
% Computational Intelligence Magazine, 2017, 12(4): 73-87".
%--------------------------------------------------------------------------

methods


function main(Algorithm,Problem)
% <algorithm> <UISDE+>
% UISDE
%------------------------------- Reference --------------------------------

%------------------------------- Copyright --------------------------------
% Copyright (c) 2018-2019 BIMK Group. You are free to use the PlatEMO for
% research purposes. All publications which use this platform or any code
% in the platform should acknowledge the use of "PlatEMO" and reference "Ye
% Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin, PlatEMO: A MATLAB platform
% for evolutionary multi-objective optimization [educational forum], IEEE
% Computational Intelligence Magazine, 2017, 12(4): 73-87".
%--------------------------------------------------------------------------   
    %% Generate the reference points and random population
   
    Population        = Problem.Initialization();
            
    
    %% Optimization
    while Algorithm.NotTerminated(Population) 
                
        Offspring_MB        = OperatorFEP_MB(Problem,Population);
        Population          = [Population,Offspring_MB];
        PopObj              = Population.objs;
        DistanceValue       = F_distance(PopObj);
        [~,rank]            = sort(DistanceValue,'ascend');                  
        % next population
        Population          = Population(rank(1:Problem.N));         	
                
    end
    
end

end 
end