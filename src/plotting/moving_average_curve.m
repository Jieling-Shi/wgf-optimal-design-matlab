function smoothed_curve = moving_average_curve(curve, window)
% MOVING_AVERAGE_CURVE Apply a trailing moving average to a curve.

curve = curve(:);
if nargin < 2 || isempty(window)
    window = 1;
end

if window <= 1
    smoothed_curve = curve;
    return;
end

n = numel(curve);
smoothed_curve = zeros(n, 1);
prefix = cumsum(curve);

for t = 1:n
    start_idx = max(1, t - window + 1);
    if start_idx == 1
        smoothed_curve(t) = prefix(t) / t;
    else
        smoothed_curve(t) = (prefix(t) - prefix(start_idx - 1)) / (t - start_idx + 1);
    end
end
end
