function mean_current_curve = aggregate_pso_current_curves(all_current_curves)
% AGGREGATE_PSO_CURRENT_CURVES Aggregate raw PSO current curves by mean.

if isempty(all_current_curves)
    error('aggregate_pso_current_curves: all_current_curves must be non-empty.');
end

mask = ~isnan(all_current_curves);
counts = sum(mask, 1);
sums = sum(all_current_curves .* mask, 1);

mean_current_curve = sums ./ counts;
mean_current_curve = mean_current_curve(:);
end
