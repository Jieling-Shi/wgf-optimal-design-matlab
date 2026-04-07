function [rhoM_opt, t, fvals_each, elapsed_per_iter] = dopt_ball_fixed(f, df, dof, dox, ...
                                                                       rhoM, N, r, ...
                                                                       Iterations, tol, alpha)
% dopt_ball_fixed
%   Wasserstein-type gradient flow for D-optimal design on a ball {x: ||x||_2 <= r}.
%
% INPUT:
%   f           : cell array of length dof, f{i} : R^dox -> R
%   df          : cell array of size (dof x dox),
%                 df{i,j} : R^dox -> partial f_i / partial x_j
%   dof         : number of basis functions
%   dox         : dimension of x
%   rhoM        : N x dox matrix, initial particles (design points)
%   N           : number of particles (should match size(rhoM,1))
%   r           : radius of the ball constraint (unit ball => r = 1)
%   Iterations  : maximum number of WGF iterations
%   tol         : stopping tolerance on ||rhoM_new - rhoM||_F
%   alpha       : step sizes; either scalar or vector of length >= Iterations
%
% OUTPUT:
%   rhoM_opt    : N x dox matrix, final particle positions (design)
%   t           : vector of Frobenius norms per iteration
%   fvals_each  : vector of log(det(M)) values per iteration
%   elapsed_per_iter : wall-clock time per iteration (seconds)
%
% NOTE:
%   This implementation performs *gradient ascent* on log(det(M)).
%   If you prefer to *minimize* -log(det(M)), flip the sign
%   in the update step (see comment below).

    % Basic checks
    [N_rho, d_rho] = size(rhoM);
    if N_rho ~= N
        warning('dopt_ball_fixed: N does not match size(rhoM,1). Using N = size(rhoM,1).');
        N = N_rho;
    end
    if d_rho ~= dox
        error('dopt_ball_fixed: dox does not match size(rhoM,2).');
    end

    t                = zeros(Iterations, 1);
    fvals_each       = zeros(Iterations, 1);
    elapsed_per_iter = zeros(Iterations, 1);

    % Main WGF iterations
    for k = 1:Iterations
        iter_tic = tic;

        %--------------------------------------------------------------
        % 1. Information matrix M(rhoM) = (1/N) sum_i f(x_i) f(x_i)^T
        %--------------------------------------------------------------
        Fmat = zeros(dof, N);    % columns = f(x_i)
        for i = 1:N
            x = rhoM(i, :).';    % column vector (dox x 1)
            for a = 1:dof
                Fmat(a, i) = f{a}(x);
            end
        end
        M = (Fmat * Fmat.') / N;

        % Small regularization & Cholesky for stable logdet and inverse
        eps_reg = 1e-10;
        [R, p] = chol(M);
        if p > 0
            M = M + eps_reg * eye(dof);
            [R, p2] = chol(M);
            if p2 > 0
                error('dopt_ball_fixed: Information matrix M is not SPD even after regularization.');
            end
        end

        % log(det(M)) via Cholesky: logdet(M) = 2 * sum(log(diag(R)))
        logdetM = 2 * sum(log(diag(R)));
        fvals_each(k) = logdetM;

        % Precompute M^{-1} using R
        Minv = R \ (R' \ eye(dof));   % more stable than inv(M)

        %--------------------------------------------------------------
        % 2. Gradient wrt each particle x_i
        %    grad_x_i = (2/N) * J_i^T * (M^{-1} f_i)
        %--------------------------------------------------------------
        grad = zeros(N, dox);   % gradient for each particle

        for i = 1:N
            x = rhoM(i, :).';   % (dox x 1)

            % f_i
            fi = zeros(dof, 1);
            for a = 1:dof
                fi(a) = f{a}(x);
            end

            % J_i: dof x dox
            Ji = zeros(dof, dox);
            for a = 1:dof
                for b = 1:dox
                    Ji(a, b) = df{a, b}(x);
                end
            end

            % M^{-1} f_i
            Minv_fi = Minv * fi;

            % Gradient wrt x_i
            gi = (2 / N) * (Ji.' * Minv_fi);   % (dox x 1)
            grad(i, :) = gi.';                 % row vector
        end

        %--------------------------------------------------------------
        % 3. Gradient step + projection to ball {x: ||x||_2 <= r}
        %--------------------------------------------------------------
        if numel(alpha) == 1
            ak = alpha;
        else
            if k <= numel(alpha)
                ak = alpha(k);
            else
                ak = alpha(end);
            end
        end

        % Gradient ascent on log(det(M)):
        rhoM_new = rhoM + ak * grad;
        % If you want to MINIMIZE -log(det(M)), use:
        %   rhoM_new = rhoM - ak * grad;

        % Projection onto ball of radius r
        rhoM_proj = zeros(size(rhoM_new));
        for i = 1:N
            xi = rhoM_new(i, :);
            ni = norm(xi, 2);
            if ni > r
                rhoM_proj(i, :) = (r / ni) * xi;
            else
                rhoM_proj(i, :) = xi;
            end
        end

        %--------------------------------------------------------------
        % 4. Stopping criterion based on Frobenius norm
        %--------------------------------------------------------------
        diff = rhoM_proj - rhoM;
        t(k) = norm(diff, 'fro');

        rhoM = rhoM_proj;   % update particles
        elapsed_per_iter(k) = toc(iter_tic);

        if t(k) < tol
            t                = t(1:k);
            fvals_each       = fvals_each(1:k);
            elapsed_per_iter = elapsed_per_iter(1:k);
            break;
        end
    end

    rhoM_opt = rhoM;
end
