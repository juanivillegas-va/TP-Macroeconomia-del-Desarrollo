function [m, pasos, st_pasos] = calibrar_phi(dato, curva, sts, prm, gr, pS_ref, tol, tol_dato, maxit, detalle)
% CALIBRAR_PHI  phi con el que el financiamiento externo / PIB del modelo
% iguala al dato.
%   1. En la curva (barrido de phi; solo los equilibrios que convergieron)
%      busca dos phi vecinos cuyo ratio encierra al dato e interpola
%      linealmente (phi_interp).
%   2. Confirma: resuelve el equilibrio en ese phi, arrancando de precios
%      interpolados. Si el ratio queda a mas de tol_dato del dato, ese phi
%      reemplaza al extremo del tramo del mismo lado y se vuelve a interpolar
%      (regula falsi), hasta maxit veces.
%   Devuelve:
%     m         medidas del ultimo phi resuelto, con m.dato, m.phi_interp y
%               m.ok (true si convergio y quedo a menos de tol_dato del dato).
%               m = [] si el dato queda fuera de la curva.
%     pasos     medidas de cada equilibrio resuelto aca (para sumar a la curva)
%     st_pasos  sus (v, g), para arrancar otros equilibrios desde ahi
pasos = {}; st_pasos = {};
ok = [curva.converged];
c = curva(ok); s = sts(ok);
[~, o] = sort([c.phi]); c = c(o); s = s(o);
ef = [c.ExtFin_GDP];
d = ef - dato;

% el dato ya esta en la curva
[dmin, i] = min(abs(d));
if dmin < tol_dato
    fprintf('    el phi %.4f del barrido ya da %.4f\n', c(i).phi, ef(i));
    m = c(i); m.dato = dato; m.phi_interp = m.phi; m.ok = true;
    pasos = []; st_pasos = {};
    return
end

% tramo que encierra al dato
j = find(d(1:end-1).*d(2:end) < 0);
if isempty(j)
    fprintf('    el dato %.3f queda fuera de la curva (FinExt/PIB entre %.3f y %.3f): ampliar phis\n', ...
        dato, min(ef), max(ef));
    m = []; pasos = []; st_pasos = {};
    return
end
if numel(j) > 1
    fprintf('    OJO: la curva no es monotona cerca del dato (%d tramos lo cruzan); se usa el de phi mas chico\n', numel(j));
end
j = j(1);
lo = c(j); hi = c(j + 1); st_lo = s{j}; st_hi = s{j + 1};

for it = 1:maxit
    peso = (dato - lo.ExtFin_GDP)/(hi.ExtFin_GDP - lo.ExtFin_GDP);   % 0 = lo, 1 = hi
    phi = lo.phi + peso*(hi.phi - lo.phi);
    if it == 1, phi_interp = phi; end
    guess = (1 - peso)*[lo.r lo.w lo.pS] + peso*[hi.r hi.w hi.pS];
    if peso < 0.5, st = st_lo; else, st = st_hi; end
    fprintf('  intento %d: phi %.4f, entre %.4f (%.4f) y %.4f (%.4f)\n', it, phi, ...
        lo.phi, lo.ExtFin_GDP, hi.phi, hi.ExtFin_GDP);
    [m, st] = resolver_phi(prm, gr, phi, guess, st, pS_ref, tol, detalle);
    pasos{end + 1} = m; st_pasos{end + 1} = st; %#ok<AGROW>
    if ~m.converged || abs(m.ExtFin_GDP - dato) < tol_dato, break; end
    if (m.ExtFin_GDP - dato)*(lo.ExtFin_GDP - dato) > 0
        lo = m; st_lo = st;
    else
        hi = m; st_hi = st;
    end
end
pasos = [pasos{:}];
m.dato = dato; m.phi_interp = phi_interp;
m.ok = m.converged && abs(m.ExtFin_GDP - dato) < tol_dato;
if ~m.ok
    fprintf('    OJO: despues de %d intentos el ratio da %.4f (dato %.3f, error %.1e)\n', ...
        numel(pasos), m.ExtFin_GDP, dato, m.max_err);
end
end
