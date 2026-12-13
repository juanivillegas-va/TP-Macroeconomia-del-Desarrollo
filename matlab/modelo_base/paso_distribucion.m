function g = paso_distribucion(pol, a, gam, mu, g)
% PASO_DISTRIBUCION  Un paso de la ley de movimiento de (riqueza, talento):
% la misma matriz que arma distribucion.m, aplicada una sola vez.
%   pol: Na x Nzz riqueza elegida; g: Na x Nzz distribucion de hoy.
%   Devuelve la distribucion del periodo siguiente.
[Na, Nzz] = size(pol);
N = Na*Nzz;
[k, wt] = ubicar(a, pol);
src = (1:N)';
d1 = sub2ind([Na Nzz], k(:), reshape(repmat(1:Nzz, Na, 1), [], 1));
Tc = sparse([d1; d1 + 1], [src; src], gam*[wt(:); 1 - wt(:)], N, N);
Ln = sparse([k(:); k(:) + 1], [src; src], (1 - gam)*[wt(:); 1 - wt(:)], Na, N);
gv = g(:);
gn = Tc*gv + reshape((Ln*gv)*mu(:)', [], 1);
g = reshape(gn / sum(gn), Na, Nzz);
end
