function r = resumen(gamma, T, S, info)
% RESUMEN  Vidas medias de una transicion (lo usa correr_transicion.m).
r.gamma = gamma; r.T = T; r.S = S; r.info = info;
r.t12_S   = vida_media(S.TFP_S, S.ini.TFP_S, S.fin.TFP_S);
r.t12_M   = vida_media(S.TFP_M, S.ini.TFP_M, S.fin.TFP_M);
r.t12_PTF = vida_media(S.TFP,   S.ini.TFP,   S.fin.TFP);
r.t12_K   = vida_media(S.K,     S.ini.K,     S.fin.K);
% desde el impacto: la PTF puede pasarse de largo en el anio del shock (en
% servicios cae por debajo de su nivel final); esta medida cuenta la mitad del
% camino entre el valor del anio 0 y el final
r.t12_S_imp = vida_media(S.TFP_S, S.TFP_S(1), S.fin.TFP_S);
r.t12_M_imp = vida_media(S.TFP_M, S.TFP_M(1), S.fin.TFP_M);
fprintf('gamma %.3f, T = %d | mitad del camino (anios): PTF servicios %.1f, industria %.1f, agregada %.1f, capital %.1f | error %.1e\n', ...
    gamma, T, r.t12_S, r.t12_M, r.t12_PTF, r.t12_K, info.error);
fprintf('            desde el impacto: PTF servicios %.1f, industria %.1f\n', r.t12_S_imp, r.t12_M_imp);
end
