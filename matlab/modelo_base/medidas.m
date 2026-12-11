function m = medidas(prm, gr, A, pS_ref)
% MEDIDAS  Producto y PTF a precios fijos del benchmark con credito perfecto (BKS).
% PTF del sector j: Y_j / (K_j^(1/3) * N_j^(2/3)), N_j = empleados + empresarios.
m.YS = A.YS; m.YM = A.YM;
m.GDP = pS_ref*A.YS + A.YM;
m.K = A.Kd;
m.KY = m.K/m.GDP;
m.TFP = m.GDP / m.K^(1/3);
m.TFP_S = A.YS / (A.KS^(1/3) * (A.LS + A.NS)^(2/3));
m.TFP_M = A.YM / (A.KM^(1/3) * (A.LM + A.NM)^(2/3));
m.NS = A.NS; m.NM = A.NM;
m.size_S = A.LS/A.NS; m.size_M = A.LM/A.NM;
m.size_all = A.Ld/(A.NS + A.NM);
m.ExtFin_GDP = A.ExtFin/(A.pS*A.YS + A.YM);
m.r = A.r; m.w = A.w; m.pS = A.pS;
% empleo del 10% de establecimientos mas grandes
sizes = [A.T.LS(:); A.T.LM(:)];
mass = [A.mS(:); A.mM(:)];
keep = mass > 0; sizes = sizes(keep); mass = mass(keep);
[sizes, o] = sort(sizes, 'descend'); mass = mass(o);
cumN = cumsum(mass); totN = cumN(end);
c = find(cumN >= 0.1*totN, 1);
prev = 0; if c > 1, prev = cumN(c - 1); end
emp = sum(sizes(1:c-1).*mass(1:c-1)) + (0.1*totN - prev)*sizes(c);
m.top10 = emp / sum(sizes.*mass);
end
