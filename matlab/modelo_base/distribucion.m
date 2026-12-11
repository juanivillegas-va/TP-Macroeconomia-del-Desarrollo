function [g, it] = distribucion(pol, a, gam, mu, g0, tol, maxit)
% DISTRIBUCION  Distribucion estacionaria de (riqueza, talento). La riqueza
% elegida se reparte entre los dos nodos vecinos (loteria); con probabilidad
% 1-gamma el talento se sortea de nuevo de mu.
if nargin < 6, tol = 1e-11; end
if nargin < 7, maxit = 20000; end
[Na, Nzz] = size(pol);
N = Na*Nzz;
[k, wt] = ubicar(a, pol);
src = (1:N)';
d1 = sub2ind([Na Nzz], k(:), reshape(repmat(1:Nzz, Na, 1), [], 1));
Tc = sparse([d1; d1 + 1], [src; src], gam*[wt(:); 1 - wt(:)], N, N);
Ln = sparse([k(:); k(:) + 1], [src; src], (1 - gam)*[wt(:); 1 - wt(:)], Na, N);
if isempty(g0)
    g = zeros(Na, Nzz); g(1, :) = mu';
else
    g = g0;
end
gv = g(:); mur = mu(:)';
for it = 1:maxit
    gn = Tc*gv + reshape((Ln*gv)*mur, [], 1);
    if max(abs(gn - gv)) < tol
        gv = gn; break
    end
    gv = gn;
end
g = reshape(gv / sum(gv), Na, Nzz);
end
