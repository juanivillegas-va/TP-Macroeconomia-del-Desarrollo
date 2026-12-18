% CORRER_TRANSICION_ABIERTA  Extension: economia pequena y abierta con tasa fija.
%
% La economia arranca en el mismo estado que la cerrada (credito perfecto,
% tasa r0). En el anio 0 el credito cae de golpe a phi_fin, como en el punto 2,
% pero ahora la tasa queda fija en rstar = r0: la economia puede prestar y
% pedir prestado al exterior sin limite ni riesgo pais. La diferencia entre la
% riqueza de los hogares y el capital que usan las empresas son activos
% externos netos (B = A - K). Industria transable, servicios no transables.
%
% Usa la grilla de talento fina (grilla_fina/), como las transiciones del
% trabajo, y la saca del path al terminar. No modifica ningun archivo existente.
%
% Hace, para cada gamma:
%   1. el estado estacionario inicial (cerrado, phi = 1): de ahi sale rstar;
%   2. el estado estacionario final cerrado con phi_fin (para comparar);
%   3. el estado estacionario final abierto con phi_fin y tasa rstar;
%   4. la transicion abierta (economia_abierta/transicion_abierta.m).
% Guarda abierta.mat en resultados_prueba/transicion_<grilla>_abierta/
% (o resultados/...) e imprime una tabla cerrada contra abierta.
%
% OJO: si se corta con Ctrl+C, correr  rmpath(fullfile(pwd, 'grilla_fina'))

grilla   = 'chica';
phi_ini  = 1;
phi_fin  = 0.10;
gammas   = 0.8952427665804356;
T        = 125;
tol      = 1e-3;
retomar  = false;
guess_abierta = [1.43 1.35];   % [w pS] del estado final abierto (grilla chica, gamma 0.895)

aqui = fileparts(mfilename('fullpath'));
fina = fullfile(aqui, 'grilla_fina');
if any(strcmp(strsplit(path, pathsep), fina)), rmpath(fina); end
addpath(fullfile(aqui, 'modelo_base'), fullfile(aqui, 'transicion'), fullfile(aqui, 'economia_abierta'));
addpath(fina);

prm = parametros();
switch grilla
    case 'chica',      prm.Na = 80;  prm.Nz = 21;
    case 'intermedia', prm.Na = 150; prm.Nz = 27;
    otherwise, error('grilla tiene que ser chica o intermedia');
end
prm.Nz = prm.Nz + 4;   % grilla fina
if strcmp(grilla, 'chica'), base = fullfile(aqui, 'resultados_prueba'); else, base = fullfile(aqui, 'resultados'); end
salida = fullfile(base, ['transicion_' grilla '_abierta']);
if ~exist(salida, 'dir'), mkdir(salida); end

gr = grillas(prm);
o = vaciar_produccion(prm, 0.04);
pS_ref = o.pS;
op = struct('T', T, 'tol', tol, 'maxstep', [0.03 0.25 0.25]);

try
res = struct('gamma', {}, 'rstar', {}, 'S', {}, 'info', {}, 'cerrada_fin', {});
for i = 1:numel(gammas)
    p = prm; p.gamma = gammas(i);
    fprintf('\n===== gamma %.3f: estado inicial (cerrado, phi = %.2f)\n', p.gamma, phi_ini);
    p0 = p; p0.phi = phi_ini;
    [A, st] = equilibrio(p0, gr, [0.04 o.w o.pS]);
    [ini, st] = evaluar(p0, gr, A.r, A.w, A.pS, st);
    rstar = ini.r;
    fprintf('      tasa mundial rstar = %.4f (la del estado inicial)\n', rstar);

    p1 = p; p1.phi = phi_fin;
    fprintf('===== gamma %.3f: estado final CERRADO (phi = %.2f), para comparar\n', p.gamma, phi_fin);
    [Ac, stc] = equilibrio(p1, gr, [-0.043 0.643 0.726]);
    [finc, ~] = evaluar(p1, gr, Ac.r, Ac.w, Ac.pS, stc);

    fprintf('===== gamma %.3f: estado final ABIERTO (phi = %.2f, r = %.4f)\n', p.gamma, phi_fin, rstar);
    [Aa, sta] = equilibrio_abierta(p1, gr, rstar, guess_abierta);
    [fin, sta] = evaluar(p1, gr, rstar, Aa.w, Aa.pS, sta); fin.v = sta.v;

    fprintf('===== gamma %.3f: transicion abierta (T = %d)\n', p.gamma, T);
    opi = op;
    opi.checkpoint = fullfile(salida, sprintf('checkpoint_abierta_gamma%.4f_T%d.mat', p.gamma, T));
    if retomar && exist(opi.checkpoint, 'file')
        C = load(opi.checkpoint); opi.X0 = C.Xg;
        fprintf('      retomando desde el checkpoint (iteracion %d, error %.1e)\n', C.it, C.err);
    end
    [S, info] = transicion_abierta(p1, gr, ini, fin, pS_ref, rstar, opi);

    mi = medidas(p0, gr, ini, pS_ref); mc = medidas(p1, gr, finc, pS_ref);
    res(end + 1) = struct('gamma', p.gamma, 'rstar', rstar, 'S', S, 'info', info, 'cerrada_fin', mc); %#ok<SAGROW>

    fprintf('\n gamma %.3f | estado final con phi = %.2f contra el inicial\n', p.gamma, phi_fin);
    fprintf('                          cerrada     abierta\n');
    fprintf('   tasa                  %7.2f%%    %7.2f%%\n', 100*mc.r, 100*rstar);
    fprintf('   perdida PTF servicios %7.1f%%    %7.1f%%\n', 100*(1 - mc.TFP_S/mi.TFP_S), 100*(1 - S.fin.TFP_S/mi.TFP_S));
    fprintf('   perdida PTF industria %7.1f%%    %7.1f%%\n', 100*(1 - mc.TFP_M/mi.TFP_M), 100*(1 - S.fin.TFP_M/mi.TFP_M));
    fprintf('   perdida PIB           %7.1f%%    %7.1f%%\n', 100*(1 - mc.GDP/mi.GDP), 100*(1 - S.fin.GDP/mi.GDP));
    fprintf('   capital / inicial     %7.2f     %7.2f\n', mc.K/mi.K, S.fin.K/mi.K);
    fprintf('   activos externos/PIB  %7.2f     %7.2f\n', 0, S.fin.B_GDP);
    save(fullfile(salida, 'abierta.mat'), 'res', 'phi_ini', 'phi_fin', 'grilla');
end
catch err
    rmpath(fina);
    rethrow(err);
end
rmpath(fina);
fprintf('\nResultados en %s\n', salida);
