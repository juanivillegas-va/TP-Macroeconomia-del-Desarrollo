function guardar_phi(P, salida)
% GUARDAR_PHI  Tabla del barrido en phi (punto1_phi.csv y punto1_phi.tex) y,
% si ya esta punto1.mat en la misma carpeta, el grafico de la tasa de interes
% (punto1_tasa.png, grafico_tasa.m).
n = numel(P.phi);
fid = fopen(fullfile(salida, 'punto1_phi.csv'), 'w');
fprintf(fid, 'phi,finext_pib,r,perdida_PTF_S,perdida_PTF_M,perdida_PIB,error\n');
for i = 1:n
    fprintf(fid, '%.3f,%.4f,%.5f,%.6f,%.6f,%.6f,%.2e\n', P.phi(i), P.finext(i), P.r(i), ...
        P.perdida_PTF_S(i), P.perdida_PTF_M(i), P.perdida_PIB(i), P.error(i));
end
fclose(fid);

c = @(v, f) regexprep(strrep(sprintf(f, v), '.', '{,}'), '^-', '$-$');
fid = fopen(fullfile(salida, 'punto1_phi.tex'), 'w');
fprintf(fid, '\\begin{tabular}{cccccc}\n\\toprule\n');
fprintf(fid, '$\\phi$ & Fin. externo / PIB & $r$ & PTF servicios & PTF manufacturas & PIB \\\\\n\\midrule\n');
for i = 1:n
    if P.phi(i) == 1     % la referencia: no pierde nada
        fprintf(fid, '1 & %s & %s\\%% & -- & -- & -- \\\\\n', c(P.finext(i), '%.2f'), c(100*P.r(i), '%.1f'));
        continue
    end
    fprintf(fid, '%s & %s & %s\\%% & %s\\%% & %s\\%% & %s\\%% \\\\\n', c(P.phi(i), formato_phi(P.phi(i))), c(P.finext(i), '%.2f'), ...
        c(100*P.r(i), '%.1f'), c(100*P.perdida_PTF_S(i), '%.1f'), c(100*P.perdida_PTF_M(i), '%.1f'), c(100*P.perdida_PIB(i), '%.1f'));
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n');
fclose(fid);

f1 = fullfile(salida, 'punto1.mat');
if exist(f1, 'file')
    S = load(f1);
    grafico_tasa(S.R, salida, P);
end
fprintf('Barrido en phi guardado en %s\n', salida);
end

function f = formato_phi(phi)
% 1, 0,10, 0,05, 0,005...
if phi == 1, f = '%g';
elseif abs(round(phi*100) - phi*100) < 1e-9, f = '%.2f';
else, f = '%g'; end
end
