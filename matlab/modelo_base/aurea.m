function [ap, f] = aurea(x, a, Wc, beta, sigma, P, jb, off)
% AUREA  Seccion aurea vectorizada en el tramo [a(k), a(k+1)], k = jb + off.
% Dentro de un tramo la continuacion es lineal, asi que el objetivo es concavo.
[Na, Nzz] = size(x);
a = a(:);
k = jb + off;
valid = (k >= 1) & (k <= Na - 1);
k(~valid) = 1;
ak = reshape(a(k), Na, Nzz);  ak1 = reshape(a(k + 1), Na, Nzz);
lo = ak;  hi = min(ak1, x - 1e-10);
valid = valid & (hi > lo);
lo(~valid) = 0; hi(~valid) = 0;
J = repmat(1:Nzz, Na, 1);
i1 = sub2ind([Na Nzz], k, J);
W1 = Wc(i1); W2 = Wc(i1 + 1);
da = ak1 - ak;
fobj = @(q) (max(x - q, 1e-300)/P).^(1 - sigma)/(1 - sigma) + ...
    beta*((ak1 - q)./da .* W1 + (q - ak)./da .* W2);
g = 0.6180339887498949;
a1 = hi - g*(hi - lo);  a2 = lo + g*(hi - lo);
f1 = fobj(a1);  f2 = fobj(a2);
for it = 1:45
    m = f1 > f2;
    hi(m) = a2(m);   lo(~m) = a1(~m);
    a1 = hi - g*(hi - lo);  a2 = lo + g*(hi - lo);
    f1 = fobj(a1);  f2 = fobj(a2);
end
ap = a1;  f = f1;
m = f2 > f1;  ap(m) = a2(m);  f(m) = f2(m);
f(~valid) = -Inf;
end
