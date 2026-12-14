function [A, st, info] = equilibrio(prm, gr, guess, st, tol, maxit, verbose)
% EQUILIBRIO  Precios (r, w, pS) que vacian capital, trabajo y servicios.
% Newton-Broyden sobre (r, log w, log pS), con jacobiano por diferencias finitas
% de paso grande, pasos acotados y busqueda lineal hacia atras.
if nargin < 4 || isempty(st), st.v = []; st.g = []; end
if nargin < 5 || isempty(tol), tol = 1e-4; end
if nargin < 6 || isempty(maxit), maxit = 40; end
if nargin < 7, verbose = true; end
h = [0.002; 0.004; 0.004];
maxstep = [0.01; 0.10; 0.10];
rmin = -prm.delta + 1e-3;
if isfield(prm, 'rmin'), rmin = prm.rmin; end   % piso de r (con phi = 0 puede hacer falta r < -delta)
t0 = tic; nfev = 0;
x = [max(guess(1), rmin); log(guess(2)); log(guess(3))];
[f, A, st] = residuos(prm, gr, x, st); nfev = nfev + 1;
mostrar(verbose, x, f, A, t0);
best_err = max(abs(f)); best_x = x;
if best_err >= tol
    [J, st, n] = jacobiano(prm, gr, x, f, st, h, rmin); nfev = nfev + n;
end
since = 0;
for it = 1:maxit
    if max(abs(f)) < tol, break; end
    dx = -J\f;
    sc = max(abs(dx)./maxstep);
    if sc > 1, dx = dx/sc; end
    lam = 1; accepted = false;
    for ls = 1:4
        xn = x + lam*dx; xn(1) = max(xn(1), rmin);
        [fn, An, st] = residuos(prm, gr, xn, st); nfev = nfev + 1;
        mostrar(verbose, xn, fn, An, t0);
        if norm(fn) < norm(f) || ls == 4
            accepted = norm(fn) < norm(f);
            break
        end
        lam = lam/2;
    end
    s = xn - x; y = fn - f;
    x = xn; f = fn; A = An;
    if max(abs(f)) < best_err, best_err = max(abs(f)); best_x = x; end
    since = since + 1;
    if ~accepted || since >= 6
        [J, st, n] = jacobiano(prm, gr, x, f, st, h, rmin); nfev = nfev + n; since = 0;
    else
        J = J + ((y - J*s)*s')/(s'*s);
    end
end
if best_err < max(abs(f))
    [f, A, st] = residuos(prm, gr, best_x, st); nfev = nfev + 1;
end
info.max_err = max(abs(f));
info.converged = info.max_err < tol;
info.nfev = nfev;
end

function [f, A, st] = residuos(prm, gr, x, st)
[A, st] = evaluar(prm, gr, x(1), exp(x(2)), exp(x(3)), st);
f = [A.ex_K; A.ex_L; A.ex_S];
end

function [J, st, n] = jacobiano(prm, gr, x, f0, st, h, rmin)
J = zeros(3, 3); n = 0;
for i = 1:3
    xh = x; xh(i) = xh(i) + h(i);
    if i == 1 && xh(1) < rmin, xh(1) = x(1) - h(1); end
    [fh, ~, st] = residuos(prm, gr, xh, st); n = n + 1;
    J(:, i) = (fh - f0)/(xh(i) - x(i));
end
end

function mostrar(verbose, x, f, A, t0)
if verbose
    fprintf('    r=%.5f w=%.5f pS=%.5f | K %+.2e L %+.2e S %+.2e (itv %d itg %d, %.0fs)\n', ...
        x(1), exp(x(2)), exp(x(3)), f(1), f(2), f(3), A.itv, A.itg, toc(t0));
end
end
