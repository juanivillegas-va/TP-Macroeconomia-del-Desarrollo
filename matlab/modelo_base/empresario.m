function [K, L, Y, PI, F] = empresario(p, z, a, w, r, delta, phi, kappa, alpha, theta)
% EMPRESARIO  Problema estatico del empresario de un sector (BKS, Prop. 1).
%   z: 1 x Nz talentos; a: Na x 1 riquezas. Salidas Na x Nz:
%   K capital, L trabajo, Y producto neto del costo fijo (unidades fisicas),
%   PI beneficio, F = 1 si puede operar.
% Cota de capital: raiz mayor de
%   (1+r)(a - p*kappa) = (1 - phi + r + phi*delta) k - phi * max_l {p z k^a l^t - w l}.
R = r + delta;
b = alpha / (1 - theta);
G = (1 - theta) * (p*z).^(1/(1 - theta)) * (theta/w)^(theta/(1 - theta));   % 1 x Nz
if R > 0
    ku = (b*G/R).^(1/(1 - b));                                              % sin restriccion
else
    ku = Inf(size(G));     % alquilar capital no cuesta: se usa todo lo que permite la restriccion
end
Na = numel(a); Nz = numel(z);
K = repmat(ku, Na, 1);
F = true(Na, Nz);
if phi < 1
    rhs = (1 + r) * (a - p*kappa) * ones(1, Nz);
    c1 = 1 - phi + r + phi*delta;
    if phi <= 0
        F = rhs >= 0;
        K = min(K, rhs / c1);
    else
        Gm = repmat(G, Na, 1); kum = repmat(ku, Na, 1);
        kmin = repmat((phi*G*b/c1).^(1/(1 - b)), Na, 1);
        hmin = c1*kmin - phi*Gm.*kmin.^b;
        F = rhs >= hmin;
        % cota finita con h(kbig) > rhs (sirve tambien si ku es infinito)
        kbig = max((2*phi*Gm/c1).^(1/(1 - b)), 2*max(rhs, 0)/c1) + kmin;
        kum = min(kum, kbig);
        hku = c1*kum - phi*Gm.*kum.^b;
        % raiz mayor, entre kmin y ku
        m1 = F & (hku > rhs) & (kum > kmin);
        lo = kmin; hi = kum;
        for it = 1:80
            mid = 0.5*(lo + hi);
            ok = c1*mid - phi*Gm.*mid.^b <= rhs;
            lo(ok) = mid(ok); hi(~ok) = mid(~ok);
        end
        K(m1) = lo(m1);
        % raiz menor, entre ku y kmin (ku a la izquierda del minimo de h)
        m2 = F & (hku > rhs) & (kum <= kmin);
        lo = kum; hi = kmin;
        for it = 1:80
            mid = 0.5*(lo + hi);
            ok = c1*mid - phi*Gm.*mid.^b <= rhs;
            hi(ok) = mid(ok); lo(~ok) = mid(~ok);
        end
        K(m2) = hi(m2);
    end
    K(~F) = 0;
end
zm = repmat(z, Na, 1);
L = (theta*p*zm.*K.^alpha / w).^(1/(1 - theta));
Yb = zm .* K.^alpha .* L.^theta;
PI = p*Yb - R*K - w*L - (1 + r)*p*kappa;
Y = Yb - kappa;
PI(~F) = -1e10; L(~F) = 0; Y(~F) = 0;
end
