function T = tablas(prm, gr, r, w, pS)
% TABLAS  Problema estatico de los dos sectores y eleccion de ocupacion.
[T.KS, T.LS, T.YS, T.PIS, T.FS] = empresario(pS, gr.z, gr.a, w, r, prm.delta, prm.phi, prm.kappa_S, prm.alpha, prm.theta);
[T.KM, T.LM, T.YM, T.PIM, T.FM] = empresario(1,  gr.z, gr.a, w, r, prm.delta, prm.phi, prm.kappa_M, prm.alpha, prm.theta);
[T.pW, T.pS, T.pM, T.inc] = ocupacion(w, prm.xi, T.PIS, T.FS, T.PIM, T.FM);
end
