function [S, info] = transicion_abierta(prm, gr, ini, fin, pS_ref, rstar, opciones)
% TRANSICION_ABIERTA  Igual que transicion/transicion.m, pero con economia
% pequena y abierta: la tasa queda fija en rstar todos los anios y el mercado de
% capitales no tiene que cerrar adentro (la diferencia entre riqueza y capital
% son activos externos netos, B = A - K). Se buscan solo (w_t, pS_t) para que
% cierren trabajo y servicios. La industria es transable (su saldo es el
% comercial) y los servicios no.
%
% Texto original de transicion.m:
% Transicion entre estados estacionarios de BKS con prevision
% perfecta, como en Buera y Shin (2013, apendice B.2).
%
%   La economia arranca en t = 1 con la distribucion ini.g (estado estacionario
%   anterior al shock). Desde t = 1 rige el credito nuevo (prm.phi, o un camino
%   opciones.phi) y la gente conoce todos los precios futuros. En t = T + 1 la
%   economia esta en el estado estacionario final, con valor fin.v.
%
%   Para un camino de precios (r_t, w_t, pS_t), t = 1..T:
%     1. hacia atras, de T a 1: un paso de Bellman por anio (tablas + mejora)
%        con el valor del anio siguiente -> politica de ahorro de cada anio;
%     2. hacia adelante, de 1 a T: agregados y excesos de demanda de cada anio,
%        y un paso de la distribucion (paso_distribucion);
%     3. se corrige el camino de precios y se repite hasta que todos los
%        mercados cierran todos los anios.
%   La correccion usa el jacobiano "de corto plazo" de los excesos de demanda
%   (distribucion fija, un paso de Bellman), amortiguado.
%
%   Entradas:
%     prm     parametros de la economia despues del shock
%     gr      grillas
%     ini     estructura con g (distribucion inicial) y r, w, pS (precios iniciales)
%     fin     estructura con v, g y r, w, pS del estado estacionario final
%     pS_ref  precio de servicios para valuar el producto (benchmark de BKS)
%     opciones (todas opcionales):
%       .T        horizonte (125)
%       .phi      camino de phi, 1 x T (por defecto prm.phi todos los anios)
%       .tol      error maximo de los mercados (1e-3)
%       .maxit    iteraciones maximas (300)
%       .amort    amortiguacion de la correccion (0.5)
%       .X0       camino inicial de precios, T x 3 [r w pS]
%       .maxstep  cambio maximo por iteracion de (r, log w, log pS) ([0.01 0.05 0.05])
%       .suavizar peso de los anios vecinos al corregir precios (0.5): la
%                 correccion de cada anio se promedia con la de los anios de al
%                 lado, (1-s)*propia + s/2*(anterior + siguiente). Evita que la
%                 correccion oscile anio contra anio. 0 = sin suavizar.
%       .checkpoint  archivo .mat donde se guarda el camino de precios en cada
%                 iteracion (variable Xg, T x 3 [r w pS]); '' = no guardar.
%                 Sirve para cortar una corrida y retomarla con .X0 = Xg.
%       .verbose  (true)
%
%   Salida S: caminos (T x 1) de precios, excesos de demanda, PTF por sector,
%   PIB, capital, etc., mas los valores de los dos estados estacionarios.

if nargin < 7, opciones = struct(); end
op = struct('T', 125, 'phi', [], 'tol', 1e-3, 'maxit', 300, 'amort', 0.5, ...
            'X0', [], 'verbose', true, 'maxstep', [0.01, 0.05, 0.05], 'checkpoint', '', 'suavizar', 0.5);
f = fieldnames(opciones);
for i = 1:numel(f), op.(f{i}) = opciones.(f{i}); end
T = op.T;
if isempty(op.phi), op.phi = prm.phi*ones(1, T); end
rmin = -prm.delta + 1e-3;

% precios en (r, log w, log pS)
Xfin = [fin.r, log(fin.w), log(fin.pS)];
if isempty(op.X0)
    X = repmat(Xfin, T, 1);
else
    X = [op.X0(:, 1), log(op.X0(:, 2)), log(op.X0(:, 3))];
end
X(:, 1) = rstar;                 % tasa fija

% jacobiano de corto plazo, evaluado en el estado estacionario final
J = jacobiano_corto(prm, gr, fin, op.phi(end));
Jinv = inv(J(2:3, 2:3));          % solo trabajo y servicios respecto de (log w, log pS)
maxstep = op.maxstep(:)';

t0 = tic;
hist = zeros(op.maxit, 1);
am = op.amort*ones(T, 3);       % amortiguacion por anio y mercado (adaptativa)
best = struct('err', Inf, 'X', X);   % mejor camino encontrado
Fprev = [];
for it = 1:op.maxit
    [F, Ag, gs] = evaluar_camino(prm, gr, ini.g, fin.v, X, op.phi);
    F(:, 1) = 0;                  % el capital no es condicion: lo que falta o sobra va al exterior
    err = max(abs(F(:)));
    hist(it) = err;
    if op.verbose
        [~, tpeor] = max(max(abs(F), [], 2));
        fprintf('  it %3d | error %.2e (anio %d) | L %.1e S %.1e | %.0fs\n', it, err, tpeor - 1, ...
            max(abs(F(:, 2))), max(abs(F(:, 3))), toc(t0));
    end
    if err < best.err
        best.err = err; best.X = X;
    end
    if ~isempty(op.checkpoint)
        Xg = [X(:, 1), exp(X(:, 2)), exp(X(:, 3))]; %#ok<NASGU>
        save(op.checkpoint, 'Xg', 'it', 'err');
    end
    if err < op.tol, break; end
    % si el exceso de un anio cambia de signo (oscila), ese anio corrige mas
    % suave; si no, la amortiguacion vuelve de a poco a op.amort
    if ~isempty(Fprev)
        osc = sign(F) ~= sign(Fprev) & abs(F) > op.tol;
        am(osc) = max(am(osc)/2, 0.02);
        am(~osc) = min(am(~osc)*1.2, op.amort);
    end
    Fprev = F;
    dX = zeros(T, 3);
    dX(:, 2:3) = -am(:, 2:3) .* (F(:, 2:3) * Jinv');   % la tasa no se mueve
    if op.suavizar > 0
        sv = op.suavizar;
        dX = (1 - sv)*dX + (sv/2)*([dX(1, :); dX(1:end-1, :)] + [dX(2:end, :); dX(end, :)]);
    end
    sc = max(bsxfun(@rdivide, abs(dX), maxstep), [], 2);
    sc = max(sc, 1);
    dX = bsxfun(@rdivide, dX, sc);
    X = X + dX;
    X(:, 1) = rstar;
end
% si no llego a la tolerancia, se queda con el mejor camino encontrado
if err >= op.tol && best.err < err
    X = best.X;
    [F, Ag, gs] = evaluar_camino(prm, gr, ini.g, fin.v, X, op.phi);
    F(:, 1) = 0;
    err = max(abs(F(:)));
end
if err >= op.tol
    fprintf('  AVISO: no llego a la tolerancia (%.0e) en %d iteraciones; se usa el mejor camino (error %.1e)\n', ...
        op.tol, it, err);
end
info.error = err;
info.converged = err < op.tol;
info.iteraciones = it;
info.historia = hist(1:it);
info.segundos = toc(t0);

% medidas de cada anio
S.anio = (0:T-1)';
S.r = X(:, 1); S.w = exp(X(:, 2)); S.pS = exp(X(:, 3));
S.exceso = F;
campos = {'TFP', 'TFP_S', 'TFP_M', 'GDP', 'K', 'YS', 'YM', 'NS', 'NM', 'size_S', 'size_M', 'ExtFin_GDP'};
for c = 1:numel(campos), S.(campos{c}) = zeros(T, 1); end
for t = 1:T
    m = medidas(prm, gr, Ag{t}, pS_ref);
    for c = 1:numel(campos), S.(campos{c})(t) = m.(campos{c}); end
end
% riqueza, activos externos netos y cuenta corriente
S.A = zeros(T, 1);
for t = 1:T, S.A(t) = Ag{t}.Asupply; end
S.B = S.A - S.K;                 % activos externos netos (K es el capital usado)
S.B_GDP = S.B ./ S.GDP;
S.CA = [S.B(2:end) - S.B(1:end-1); NaN];   % cuenta corriente, B_{t+1} - B_t
S.CA_GDP = S.CA ./ S.GDP;
S.rstar = rstar;
S.g_final = gs;
S.phi = op.phi(:);
S.ini = medidas(prm, gr, ini, pS_ref);
S.fin = medidas(prm, gr, fin, pS_ref);
S.ini.A = ini.Asupply; S.ini.B = ini.Asupply - ini.Kd;
S.fin.A = fin.Asupply; S.fin.B = fin.Asupply - fin.Kd; S.fin.B_GDP = S.fin.B / S.fin.GDP;
end

% ---------------------------------------------------------------------------

function [F, Ag, g] = evaluar_camino(prm, gr, g0, vfin, X, phi)
% Excesos de demanda (T x 3) para un camino de precios.
T = size(X, 1);
a = gr.a(:);
Nzz = numel(gr.mu);
pols = cell(T, 1);
% hacia atras
v = vfin;
for t = T:-1:1
    p = prm; p.phi = phi(t);
    r = X(t, 1); w = exp(X(t, 2)); pS = exp(X(t, 3));
    Tt = tablas(p, gr, r, w, pS);
    x = bsxfun(@plus, (1 + r)*a, Tt.inc);
    P = indice_precios(p, pS);
    Wc = p.gamma*v + (1 - p.gamma)*(v*gr.mu)*ones(1, Nzz);
    [v, pol] = mejora(Wc, x, a, p.beta, p.sigma, P);
    pols{t} = pol;
end
% hacia adelante
F = zeros(T, 3);
Ag = cell(T, 1);
g = g0;
for t = 1:T
    p = prm; p.phi = phi(t);
    r = X(t, 1); w = exp(X(t, 2)); pS = exp(X(t, 3));
    Tt = tablas(p, gr, r, w, pS);
    x = bsxfun(@plus, (1 + r)*a, Tt.inc);
    A = agregados(p, gr, Tt, g, x - pols{t}, r, w, pS);
    A.T = Tt;
    Ag{t} = A;
    F(t, :) = [A.ex_K, A.ex_L, A.ex_S];
    g = paso_distribucion(pols{t}, a, p.gamma, gr.mu, g);
end
end

function J = jacobiano_corto(prm, gr, fin, phi)
% Respuesta de los excesos de demanda de un anio a sus propios precios, con la
% distribucion fija en la del estado final y el valor de manana en fin.v.
p = prm; p.phi = phi;
x0 = [fin.r; log(fin.w); log(fin.pS)];
h = [0.002; 0.004; 0.004];
f0 = un_anio(p, gr, fin, x0);
J = zeros(3);
for i = 1:3
    xh = x0; xh(i) = xh(i) + h(i);
    J(:, i) = (un_anio(p, gr, fin, xh) - f0)/h(i);
end
end

function f = un_anio(p, gr, fin, x)
a = gr.a(:);
Nzz = numel(gr.mu);
r = x(1); w = exp(x(2)); pS = exp(x(3));
Tt = tablas(p, gr, r, w, pS);
xx = bsxfun(@plus, (1 + r)*a, Tt.inc);
P = indice_precios(p, pS);
Wc = p.gamma*fin.v + (1 - p.gamma)*(fin.v*gr.mu)*ones(1, Nzz);
[~, pol] = mejora(Wc, xx, a, p.beta, p.sigma, P);
A = agregados(p, gr, Tt, fin.g, xx - pol, r, w, pS);
f = [A.ex_K; A.ex_L; A.ex_S];
end
