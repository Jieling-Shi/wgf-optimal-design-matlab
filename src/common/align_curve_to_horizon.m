function aligned_curve = align_curve_to_horizon(curve, horizon)
% ALIGN_CURVE_TO_HORIZON Truncate or repeat the last value to match a horizon.

curve = curve(:);
if isempty(curve)
    error('align_curve_to_horizon: input curve must be non-empty.');
end
if ~isscalar(horizon) || horizon < 1 || round(horizon) ~= horizon
    error('align_curve_to_horizon: horizon must be a positive integer.');
end

aligned_curve = curve;
if numel(aligned_curve) < horizon
    aligned_curve(end + 1:horizon, 1) = aligned_curve(end);
elseif numel(aligned_curve) > horizon
    aligned_curve = aligned_curve(1:horizon);
end
end
