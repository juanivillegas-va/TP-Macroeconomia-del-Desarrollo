function guardar(res, salida, phi_ini, phi_fin, grilla)
% GUARDAR  Imprime y guarda la tabla y los caminos (lo usa correr_transicion.m).
fprintf('\n gamma  anios idea    T | mitad del camino: PTF serv  PTF ind  PTF agr  capital | desde impacto: serv  ind | error\n');
fid = fopen(fullfile(salida, 'punto2.csv'), 'w');
fprintf(fid, 'gamma,anios_idea,T,t12_PTF_S,t12_PTF_M,t12_PTF,t12_K,t12_PTF_S_impacto,t12_PTF_M_impacto,error,convergio\n');
for i = 1:numel(res)
    r = res(i);
    fprintf('%6.3f %8.1f %6d | %18.1f %8.1f %8.1f %8.1f | %19.1f %5.1f | %.0e\n', r.gamma, 1/(1 - r.gamma), r.T, ...
        r.t12_S, r.t12_M, r.t12_PTF, r.t12_K, r.t12_S_imp, r.t12_M_imp, r.info.error);
    fprintf(fid, '%.6f,%.2f,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.2e,%d\n', r.gamma, 1/(1 - r.gamma), r.T, ...
        r.t12_S, r.t12_M, r.t12_PTF, r.t12_K, r.t12_S_imp, r.t12_M_imp, r.info.error, r.info.converged);
end
fclose(fid);
save(fullfile(salida, 'punto2.mat'), 'res', 'phi_ini', 'phi_fin', 'grilla');
end
