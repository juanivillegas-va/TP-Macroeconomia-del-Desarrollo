function [o, ok] = vaciar_produccion(prm, r, guess)
% VACIAR_PRODUCCION  (w, pS) que vacian trabajo y servicios con credito perfecto
% y r dado. Newton en (log w, log pS) con jacobiano numerico (sin toolboxes).
if nargin < 3 || isempty(guess), guess = [1.8 1.14]; end
starts = [guess; 2.0 1.17; 1.6 1.0; 2.5 1.4];
ok = false;
for s = 1:size(starts, 1)
    x = log(starts(s, :))';
    for it = 1:60
        f = res(prm, r, x);
        if ~all(isfinite(f)), break; end
        if max(abs(f)) < 1e-10, ok = true; break; end
        J = zeros(2); h = 1e-6;
        for i = 1:2
            xh = x; xh(i) = xh(i) + h;
            J(:, i) = (res(prm, r, xh) - f)/h;
        end
        dx = -J\f;
        dx = dx/max(1, max(abs(dx))/0.5);                  % paso acotado
        lam = 1;
        for ls = 1:20
            fn = res(prm, r, x + lam*dx);
            if all(isfinite(fn)) && norm(fn) < norm(f), break; end
            lam = lam/2;
        end
        x = x + lam*dx;
    end
    if ok, break; end
end
if ~ok, error('vaciar_produccion: no cierra el lado de la produccion'); end
o = lado_produccion(prm, r, exp(x(1)), exp(x(2)));
end

function f = res(prm, r, x)
o = lado_produccion(prm, r, exp(x(1)), exp(x(2)));
f = [o.ex_L; o.ex_S];
end
