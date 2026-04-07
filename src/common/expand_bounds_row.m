function bound_row = expand_bounds_row(bound, dox, name)
% EXPAND_BOUNDS_ROW Expand scalar or vector bounds to a 1-by-dox row.

if isscalar(bound)
    bound_row = repmat(bound, 1, dox);
elseif numel(bound) == dox
    bound_row = reshape(bound, 1, dox);
else
    error('expand_bounds_row: %s must be scalar or length %d.', name, dox);
end
end
