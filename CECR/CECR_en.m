classdef CECR_en < PROBLEM
% <multi> <real>  

        properties
            x_current; % Store current test sample
            y_current;
            nominal_idx;
            immutable_idx;
            num_idx;
            cat_idx;
            upper_bound;
            lower_bound;
            MB;
            model;
            range;
        end

    methods
        %% Class Constructor 
        function obj = CECR_en(x_current,y_current,nominal_idx, immutable_idx,...
                num_idx,cat_idx,upper_bound,lower_bound, MB,model)
            if nargin > 0  
                obj.x_current           = x_current;
                obj.y_current           = y_current;
                obj.nominal_idx         = nominal_idx;
                obj.immutable_idx       = immutable_idx;
                obj.num_idx             = num_idx;
                obj.cat_idx             = cat_idx;
                obj.upper               = upper_bound;
                obj.lower               = lower_bound;
                obj.MB                  = MB;
                obj.model               = model;
                obj.D               = size(obj.x_current,2);
                obj.encoding        = ones(1,obj.D);
           
                % Other problem parameters
                obj.range           = obj.upper - obj.lower;
            
            end
        end
        %% Default settings of the problem
        function Setting(obj)
            if isempty(obj.M); obj.M = 2; end
        end
        
        %% Objective
        function [f] = CalObj(obj,PopDec)
            f = zeros(size(PopDec,1),obj.M);
            f(:,1) = model_loss(PopDec,obj.y_current, obj.model);

            f(:,2) = dist_obj(PopDec, obj.x_current, ... 
                obj.cat_idx, obj.range);
        end
                    
    end
end