function Q = robustez(gammas, opciones)
% ROBUSTEZ  Chequeo de robustez del punto 1: recalibrar al mover gamma.
%   En BKS gamma se calibra junto con los demas parametros. Con credito
%   perfecto el lado de la produccion no depende de gamma (dados los precios),
%   asi que si la tasa de interes sigue en 4% los tamanios, el peso de la
%   industria y el top 10% quedan iguales que en el benchmark. Al mover gamma
%   con todo fijo lo que cambia es el ahorro, y con el la tasa de interes.
%   Recalibrar es entonces elegir beta para que r siga en 4% con credito
%   perfecto. La tasa de cierre no se puede mantener: la fija gamma.
%
%   Para cada gamma: busca beta, y con ese beta resuelve el equilibrio con
%   credito malo (phi_bajo). Guarda cada gamma apenas termina (robustez.mat).
%
%   opciones: .phi_bajo (0.10), .Na, .Nz, .tol (1e-4), .maxit (15),
%             .maxit_hogares (80), .guesses (filas [gamma r w pS] para phi_bajo,
%             con el beta calibrado), .continuacion (1), .betas_conocidos (filas
%             [gamma beta] ya recalibrados: se saltea la busqueda), .salida
%   continuacion = n > 1 resuelve el equilibrio con credito malo en n pasos,
%   moviendo beta de a poco desde el calibrado hasta el nuevo (cada paso arranca
%   de la solucion del anterior). Sirve cuando beta cambia mucho (gamma alto).
%   beta_inicio: beta desde el que arranca la continuacion (por defecto, el
%   calibrado); los guesses tienen que ser la solucion con ese beta.
if nargin < 2, opciones = struct(); end
op = struct('phi_bajo', 0.10, 'Na', [], 'Nz', [], 'tol', 1e-4, 'maxit', 15, ...
            'maxit_hogares', 80, 'guesses', [], 'continuacion', 1, 'beta_inicio', [], 'betas_conocidos', [], 'salida', 'resultados');
f = fieldnames(opciones);
for i = 1:numel(f), op.(f{i}) = opciones.(f{i}); end
if ~exist(op.salida, 'dir'), mkdir(op.salida); end

prm0 = parametros(); prm0.maxit_hogares = op.maxit_hogares;
if ~isempty(op.Na), prm0.Na = op.Na; end
if ~isempty(op.Nz), prm0.Nz = op.Nz; end
gr = grillas(prm0);
o = vaciar_produccion(prm0, 0.04);      % precios con credito perfecto y r = 4%
pS_ref = o.pS;

archivo = fullfile(op.salida, 'robustez.mat');
Q = struct('gamma', {}, 'beta', {}, 'perfecto', {}, 'bajo', {});
if exist(archivo, 'file'), S = load(archivo); Q = S.Q; end

for g = gammas(:)'
    if any(abs([Q.gamma] - g) < 1e-9), continue; end
    t = tic;
    prm = prm0; prm.gamma = g;
    % 1) beta tal que el ahorro iguala al capital con r = 4% (credito perfecto)
    kb0 = [];
    if ~isempty(op.betas_conocidos), kb0 = find(abs(op.betas_conocidos(:, 1) - g) < 1e-6, 1); end
    if ~isempty(kb0)
        beta = op.betas_conocidos(kb0, 2); prm.beta = beta;
        [A1, st] = evaluar(prm, gr, 0.04, o.w, o.pS, struct('v', [], 'g', []));
        err1 = max(abs([A1.ex_K A1.ex_L A1.ex_S]));
    else
        [beta, A1, st, err1] = buscar_beta(prm, gr, o.w, o.pS, op.tol);
    end
    prm.beta = beta;
    m1 = medidas(prm, gr, A1, pS_ref); m1.max_err = err1; m1.gamma = g; m1.phi = 1;
    fprintf('gamma %.3f: beta %.5f (r = 4%%, error %.1e)\n', g, beta, err1);
    % 2) credito malo con ese beta
    prm.phi = op.phi_bajo;
    guess = [-0.043 0.643 0.726];
    if ~isempty(op.guesses)
        [dg, k] = min(abs(op.guesses(:, 1) - g));
        if dg < 1e-6, guess = op.guesses(k, 2:4); end
    end
    betas = beta;
    if op.continuacion > 1
        b_ini = prm0.beta; if ~isempty(op.beta_inicio), b_ini = op.beta_inicio; end
        betas = linspace(b_ini, beta, op.continuacion + 1); betas = betas(2:end);
    end
    for kb = 1:numel(betas)
        prm.beta = betas(kb);
        tol_k = op.tol; if kb < numel(betas), tol_k = 1e-3; end
        [A0, st, info] = equilibrio(prm, gr, guess, st, tol_k, op.maxit);
        guess = [A0.r A0.w A0.pS];
        fprintf('gamma %.3f: beta %.5f, phi %.2f -> r %.5f w %.5f pS %.5f (error %.1e)\n', g, betas(kb), op.phi_bajo, A0.r, A0.w, A0.pS, info.max_err);
    end
    prm.beta = beta;
    m0 = medidas(prm, gr, A0, pS_ref); m0.max_err = info.max_err; m0.gamma = g; m0.phi = op.phi_bajo;
    fprintf('gamma %.3f: phi %.2f listo, error %.1e, %.0f s\n', g, op.phi_bajo, info.max_err, toc(t));
    Q(end + 1) = struct('gamma', g, 'beta', beta, 'perfecto', m1, 'bajo', m0); %#ok<AGROW>
    save(archivo, 'Q');
end
end

function [b, A, st, err] = buscar_beta(prm, gr, w, pS, tol)
% Regula falsi (Illinois) sobre beta para que ahorro = capital con r = 4%.
st = struct('v', [], 'g', []);
    function [fb, Ab] = brecha(bb)
        p = prm; p.beta = bb;
        [Ab, st] = evaluar(p, gr, 0.04, w, pS, st);
        fb = Ab.Asupply/Ab.Kd - 1;
        fprintf('    beta %.5f: ahorro/capital - 1 = %+.2e\n', bb, fb);
    end
b0 = prm.beta; [f0, A] = brecha(b0);
if abs(f0) < tol, b = b0; err = max(abs([A.ex_K A.ex_L A.ex_S])); return; end
paso = 0.008*sign(-f0);                 % mas paciencia -> mas ahorro
b1 = b0 + paso; [f1, A1] = brecha(b1);
while sign(f1) == sign(f0)
    b0 = b1; f0 = f1;
    b1 = min(b1 + paso, 0.958); [f1, A1] = brecha(b1);
    if b1 >= 0.958 && sign(f1) == sign(f0), error('robustez: no encuentro beta'); end
end
lado = 0;
for it = 1:30
    b = (b0*f1 - b1*f0)/(f1 - f0);
    [fb, A] = brecha(b);
    if abs(fb) < tol, break; end
    if sign(fb) == sign(f1)
        b1 = b; f1 = fb; if lado == 1, f0 = f0/2; end; lado = 1;
    else
        b0 = b; f0 = fb; if lado == -1, f1 = f1/2; end; lado = -1;
    end
end
err = max(abs([A.ex_K A.ex_L A.ex_S]));
end
