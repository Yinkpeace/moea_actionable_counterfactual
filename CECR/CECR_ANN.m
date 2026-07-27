%CECR_ANN.m
classdef CECR_ANN < PROBLEM
% <multi> <real>  

    methods
        %% Default settings of the problem
        function Setting(obj)
            if isempty(obj.M); obj.M = 3; end
            
            [x_current,y_current,nominal_idx, immutable_col_idx,max_change_var,...
            num_idx,cat_idx,upper_bound,lower_bound,MB] = preprocessing_CR();
            
            obj.D               = size(x_current,2);
            obj.encoding        = ones(1,obj.D);
            obj.lower           = lower_bound;
            obj.upper           = upper_bound;

            % Other problem parameters
            obj.parameter.range           = upper_bound - lower_bound;
            obj.parameter.x_current       = x_current;
            obj.parameter.y_current       = y_current;
            obj.parameter.cat_columns     = cat_idx;
            obj.parameter.nominal_col     = nominal_idx;
            obj.parameter.num_idx         = num_idx;
            obj.parameter.immutable_col   = immutable_col_idx;
            obj.parameter.max_change_var  = max_change_var;
            obj.parameter.MB              = MB;         
            
        end
        
        %% Objective
        function [f] = CalObj(obj,PopDec)
            f = zeros(size(PopDec,1),obj.M);
            f(:,1) = crANNmodel_loss(PopDec,obj.parameter.y_current);

            f(:,2) = dist_obj(PopDec, obj.parameter.x_current, ... 
                obj.parameter.cat_columns, obj.parameter.range);

            f(:,3) = plausibility_loss_CR(PopDec);
        end

        % Repair Population
        function repairedPop = CalDec(obj,PopDec)
            %CalDec - Repair multiple invalid solutions.
            %
            %   Dec = obj.CalDec(Dec) repairs the invalid (not infeasible)
            %   decision variables in Dec.
            %
            %   An invalid solution indicates that it is out of the decision
            %   space, while an infeasible solution indicates that it does not
            %   satisfy all the constraints.
            %
            %   This function is usually called by PROBLEM.Evaluation.
            %
            %   Example:
            %       PopDec = Problem.CalDec(PopDec)
           

            repairedPop = repairCR(PopDec,obj.parameter.x_current,...
                obj.parameter.immutable_col,obj.parameter.num_idx,...
                obj.parameter.max_change_var);
        end
        % 
                    
    end
end