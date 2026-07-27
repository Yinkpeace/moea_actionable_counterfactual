function [f] = dist_obj(x,x_current,cat_features,range)

x(isnan(x)) = -2^32 - 1;
x_current(isnan(x_current)) = -2^32 - 1;
x_current = reshape(x_current, 1, []);

x_cat = x(:, cat_features);
x_org_cat = x_current(:, cat_features);

% Compute the Hamming distance for categorical features
hm_dis = sum(x_cat ~= x_org_cat, 2)/length(x_cat);
if size(hm_dis,1) > 1
    hm_dis = (hm_dis - min(hm_dis)) ./ (max(hm_dis) - min(hm_dis)+ 10^-6);
end

all_features = 1:size(x, 2);
non_cat_features = setdiff(all_features, cat_features);
x_num = x(:, non_cat_features);
x_org_num = x_current(:, non_cat_features);

% Compute Mahalanobis-like distance for numerical features
num_range = range(non_cat_features);
mah_dis = sum(abs(x_num - x_org_num) ./ num_range, 2);
if size(mah_dis,1) > 1
    mah_dis = (mah_dis - min(mah_dis)) ./ (max(mah_dis) - min(mah_dis) + 10^-6);
end

f = mah_dis + hm_dis;

end