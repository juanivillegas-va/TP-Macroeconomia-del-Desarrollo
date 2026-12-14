function guardar_robustez(Q, R, salida)
% GUARDAR_ROBUSTEZ  Compara las perdidas del punto 1 con todo fijo (R, de
% punto1.m) y con beta recalibrado para que r = 4% (Q, de robustez.m).
%   punto1_robustez.csv, punto1_robustez.tex y el grafico del punto 1 con los
%   puntos recalibrados agregados (punto1_perdidas.png).
if ~exist(salida, 'dir'), mkdir(salida); end
[~, o] = sort([Q.gamma]); Q = Q(o);
c = @(fmt, x) strrep(sprintf(fmt, x), '.', '{,}');
fid = fopen(fullfile(salida, 'punto1_robustez.csv'), 'w');
fprintf(fid, 'gamma,anios_idea,beta,PTF_S_fijo,PTF_S_recal,PTF_M_fijo,PTF_M_recal,r_bajo_recal,error\n');
fid2 = fopen(fullfile(salida, 'punto1_robustez.tex'), 'w');
fprintf(fid2, '%% Generada por guardar_robustez.m\n\\begin{tabular}{cccccc}\n\\toprule\n');
fprintf(fid2, ' & & \\multicolumn{2}{c}{PTF servicios} & \\multicolumn{2}{c}{PTF manufacturas} \\\\\n');
fprintf(fid2, '\\cmidrule(lr){3-4} \\cmidrule(lr){5-6}\n');
fprintf(fid2, '$\\gamma$ & $\\beta$ recalibrado & Todo fijo & Recalibrado & Todo fijo & Recalibrado \\\\\n\\midrule\n');
fprintf('\n Robustez (beta recalibrado para r = 4%% con credito perfecto):\n gamma   beta  | PTF S fijo  recal | PTF M fijo  recal | error\n');
for q = Q
    i = find(abs(R.gamma - q.gamma) < 1e-6, 1);
    LS = 1 - q.bajo.TFP_S/q.perfecto.TFP_S; LM = 1 - q.bajo.TFP_M/q.perfecto.TFP_M;
    err = max(q.bajo.max_err, q.perfecto.max_err);
    fS = NaN; fM = NaN; if ~isempty(i), fS = R.perdida_PTF_S(i); fM = R.perdida_PTF_M(i); end
    fprintf('%6.3f %7.4f | %8.1f%% %6.1f%% | %8.1f%% %6.1f%% | %.0e\n', q.gamma, q.beta, 100*fS, 100*LS, 100*fM, 100*LM, err);
    fprintf(fid, '%.6f,%.2f,%.5f,%.6f,%.6f,%.6f,%.6f,%.6f,%.2e\n', q.gamma, 1/(1 - q.gamma), q.beta, fS, LS, fM, LM, q.bajo.r, err);
    fprintf(fid2, '%s & %s & %s\\%% & %s\\%% & %s\\%% & %s\\%% \\\\\n', c('%.3f', q.gamma), c('%.3f', q.beta), ...
        c('%.1f', 100*fS), c('%.1f', 100*LS), c('%.1f', 100*fM), c('%.1f', 100*LM));
end
fprintf(fid2, '\\bottomrule\n\\end{tabular}\n');
fclose(fid); fclose(fid2);
try
    grafico_punto1(R, salida, Q);
catch err
    fprintf('No se pudo hacer el grafico (%s).\n', err.message);
end
end
