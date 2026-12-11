function [vnew, pol] = mejora(Wc, x, a, beta, sigma, P)
% MEJORA  Un paso de mejora de politica: busqueda en la grilla de riqueza y
% despues seccion aurea en los dos tramos vecinos del mejor nodo.
[Na, Nzz] = size(x);
a = a(:);
vnew = zeros(Na, Nzz); jb = ones(Na, Nzz);
aT = reshape(a, 1, Na);
chunk = 40;
for j0 = 1:chunk:Nzz
    jj = j0:min(Nzz, j0 + chunk - 1); nj = numel(jj);
    C = bsxfun(@minus, reshape(x(:, jj), Na, 1, nj), aT);     % (a, a', j)
    V = bsxfun(@plus, (max(C, 1e-300)/P).^(1 - sigma)/(1 - sigma), ...
        beta*reshape(Wc(:, jj), 1, Na, nj));
    V(C <= 1e-10) = -Inf;
    [best, idx] = max(V, [], 2);
    vnew(:, jj) = reshape(best, Na, nj);
    jb(:, jj) = reshape(idx, Na, nj);
end
pol = reshape(a(jb), Na, Nzz);
[apL, fL] = aurea(x, a, Wc, beta, sigma, P, jb, -1);
[apR, fR] = aurea(x, a, Wc, beta, sigma, P, jb, 0);
u = fL > vnew; vnew(u) = fL(u); pol(u) = apL(u);
u = fR > vnew; vnew(u) = fR(u); pol(u) = apR(u);
end
