function A = agregados(prm, gr, T, g, E, r, w, pS)
% AGREGADOS  Sumas sobre la distribucion y excesos de demanda (capital, trabajo,
% servicios; el mercado de manufacturas cierra por Walras).
Na = numel(gr.a); Nz = numel(gr.z);
a = gr.a(:);
mS = reshape(sum(reshape(g.*T.pS, Na, Nz, Nz), 3), Na, Nz);   % masa de empresarios S por (a, zS)
mM = reshape(sum(reshape(g.*T.pM, Na, Nz, Nz), 2), Na, Nz);   % masa de empresarios M por (a, zM)
A.mS = mS; A.mM = mM;
A.Asupply = sum(g, 2)' * a;
A.KS = sum(sum(mS.*T.KS)); A.LS = sum(sum(mS.*T.LS)); A.YS = sum(sum(mS.*T.YS)); A.NS = sum(mS(:));
A.KM = sum(sum(mM.*T.KM)); A.LM = sum(sum(mM.*T.LM)); A.YM = sum(sum(mM.*T.YM)); A.NM = sum(mM(:));
A.NW = sum(sum(g.*T.pW));
A.Etot = sum(sum(g.*E));
A.CS = prm.psi*A.Etot/pS;
A.CM = (1 - prm.psi)*A.Etot;
A.Kd = A.KS + A.KM; A.Ld = A.LS + A.LM;
A.ex_K = (A.Kd - A.Asupply)/A.Asupply;
A.ex_L = (A.Ld - A.NW)/A.NW;
A.ex_S = (A.CS - A.YS)/A.YS;
A.ex_M = (A.CM + prm.delta*A.Kd - A.YM)/A.YM;
% financiamiento externo: capital alquilado y costo fijo por encima de la riqueza propia
extS = max(bsxfun(@minus, T.KS + pS*prm.kappa_S, a), 0);
extM = max(bsxfun(@minus, T.KM + prm.kappa_M, a), 0);
A.ExtFin = sum(sum(mS.*extS)) + sum(sum(mM.*extM));
A.r = r; A.w = w; A.pS = pS;
end
