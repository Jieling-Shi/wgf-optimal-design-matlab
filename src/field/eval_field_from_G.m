function field = eval_field_from_G(fx, dfx, G)
% EVAL_FIELD_FROM_G Evaluate the unprojected particle field induced by G.

[~, dox, N] = size(dfx);
field = zeros(N, dox);

for i = 1:N
    fi = fx(:, i);
    for j = 1:dox
        gij = dfx(:, j, i);
        field(i, j) = 2 * (gij' * G * fi);
    end
end
end
