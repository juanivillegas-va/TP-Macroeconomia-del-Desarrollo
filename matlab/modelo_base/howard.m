function v = howard(v, x, pol, a, beta, sigma, P, gam, mu, nsteps)
% HOWARD  Pasos de evaluacion de politica con la politica fija.
[Na, Nzz] = size(x);
[k, wt] = ubicar(a, pol);
i1 = sub2ind([Na Nzz], k, repmat(1:Nzz, Na, 1));
uu = ((x - pol)/P).^(1 - sigma)/(1 - sigma);
for s = 1:nsteps
    W = gam*v + (1 - gam)*(v*mu)*ones(1, Nzz);
    v = uu + beta*(wt.*W(i1) + (1 - wt).*W(i1 + 1));
end
end
