function [prm, o] = calibracion(prm, rondas, calibrar_beta)
% CALIBRACION  Reproduce la calibracion de EE.UU. con credito perfecto.
%   eta = 4.84 queda fijo (AER). Con r = 0.04:
%     psi      -> participacion de la industria en el producto = 0.248
%     kappa_M  -> tamano medio en industria = 46.73
%     s_tail   -> tamano medio en servicios = 14.19
%     gamma    -> tasa de cierre anual = 10%
%     beta     -> el ahorro de los hogares iguala al capital demandado
%   El top 10% (0.688 en el AER) queda sin calibrar: da 0.628.
if nargin < 1 || isempty(prm), prm = parametros(); end
if nargin < 2 || isempty(rondas), rondas = 6; end
if nargin < 3, calibrar_beta = true; end
obj = struct('size_S', 14.19, 'size_M', 46.73, 'manuf_share', 0.248, 'exit', 0.10, 'r', 0.04);
r = obj.r;
op = optimset('TolX', 1e-12);
for k = 1:rondas
    prm.psi     = fzero(@(v) momento(setp(prm, 'psi', v), r, 'manuf_share') - obj.manuf_share, [0.80 0.97], op);
    prm.kappa_M = fzero(@(v) momento(setp(prm, 'kappa_M', v), r, 'size_M')/obj.size_M - 1, [1 15], op);
    ls          = fzero(@(v) momento(setp(prm, 's_tail', 10^v), r, 'size_S')/obj.size_S - 1, [-10 -3], op);
    prm.s_tail  = 10^ls;
    fprintf('ronda %d: psi %.6f kappa_M %.6f log10 s_tail %.6f\n', k, prm.psi, prm.kappa_M, ls);
end
o = vaciar_produccion(prm, r);
prm.gamma = 1 - obj.exit/o.exit_factor;
o = lado_produccion(prm, r, o.w, o.pS);
fprintf('w %.4f pS %.4f | tamano S %.2f M %.2f | ind %.3f | top10 %.3f | cierre %.3f | gamma %.4f\n', ...
    o.w, o.pS, o.size_S, o.size_M, o.manuf_share, o.top10, o.exit, prm.gamma);
if calibrar_beta
    gr = grillas(prm);
    st = struct('v', [], 'g', []);
    f = @(b) brecha_ahorro(setp(prm, 'beta', b), gr, r, o.w, o.pS);
    prm.beta = fzero(f, [0.88 0.95], optimset('TolX', 1e-6));
    fprintf('beta %.6f\n', prm.beta);
end
end

function prm = setp(prm, campo, valor)
prm.(campo) = valor;
prm = completar_parametros(prm);
end

function m = momento(prm, r, campo)
o = vaciar_produccion(prm, r);
m = o.(campo);
end

function d = brecha_ahorro(prm, gr, r, w, pS)
A = evaluar(prm, gr, r, w, pS);
fprintf('  beta %.5f  ahorro %.4f  capital %.4f\n', prm.beta, A.Asupply, A.Kd);
d = A.Asupply/A.Kd - 1;
end
