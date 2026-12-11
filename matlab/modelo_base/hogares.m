function [v, pol, it] = hogares(x, a, beta, sigma, P, gam, mu, v0, tol, maxit, nhow)
% HOGARES  Problema de ahorro (ecuacion de Bellman de BKS) por iteracion de
% politica modificada. Si la politica entra en un ciclo (dos optimos locales casi
% indiferentes, por el costo fijo), sigue con iteracion de valor pura.
%   x: Na x Nzz recursos del periodo; mu: Nzz x 1 distribucion de talentos.
if nargin < 9,  tol = 1e-8;  end
if nargin < 10, maxit = 150; end
if nargin < 11, nhow = 40;   end
Nzz = size(x, 2);
if isempty(v0)
    v = ((max(x, 1e-8)/P).^(1 - sigma)/(1 - sigma)) / (1 - beta);
else
    v = v0;
end
hist = []; pure = false;
for it = 1:maxit
    Wc = gam*v + (1 - gam)*(v*mu)*ones(1, Nzz);
    [vnew, pol] = mejora(Wc, x, a, beta, sigma, P);
    dv = max(max(abs(vnew - v) ./ (1 + abs(v))));
    hist(end + 1) = dv; %#ok<AGROW>
    if dv < tol
        v = vnew; break
    end
    if ~pure && it >= 9 && dv > 0.5*min(hist(end-5:end-1))
        pure = true;
    end
    if pure
        v = vnew;
    else
        v = howard(vnew, x, pol, a, beta, sigma, P, gam, mu, nhow);
    end
end
end
