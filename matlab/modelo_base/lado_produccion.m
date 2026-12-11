function o = lado_produccion(prm, r, w, pS)
% LADO_PRODUCCION  Con credito perfecto (phi = 1) la riqueza no importa para
% producir: alcanza con un hogar de riqueza 0 por talento. Devuelve agregados,
% excesos de trabajo y servicios y los momentos que se calibran.
[z, masa] = grilla_talento(prm.eta, prm.Nz, prm.s_tail, prm.alpha_theta);
Nz = prm.Nz;
mu = reshape(masa(:)*masa(:)', 1, []);              % 1 x Nz^2, columna iS + (iM-1)*Nz
[KS, LS, YS, PIS, FS] = empresario(pS, z, 0, w, r, prm.delta, 1, prm.kappa_S, prm.alpha, prm.theta);
[KM, LM, YM, PIM, FM] = empresario(1,  z, 0, w, r, prm.delta, 1, prm.kappa_M, prm.alpha, prm.theta);
[pW, pSo, pMo, inc] = ocupacion(w, prm.xi, PIS, FS, PIM, FM);
iS = repmat(1:Nz, 1, Nz);            % indice de talento S de cada columna
iM = reshape(repmat(1:Nz, Nz, 1), 1, []);
o.NW = sum(mu.*pW); o.NS = sum(mu.*pSo); o.NM = sum(mu.*pMo);
o.LS = sum(mu.*pSo.*LS(iS)); o.LM = sum(mu.*pMo.*LM(iM));
o.KS = sum(mu.*pSo.*KS(iS)); o.KM = sum(mu.*pMo.*KM(iM));
o.YS = sum(mu.*pSo.*YS(iS)); o.YM = sum(mu.*pMo.*YM(iM));
o.Inc = sum(mu.*inc);
o.Kd = o.KS + o.KM; o.Ld = o.LS + o.LM;
o.Ctot = o.Inc + r*o.Kd;                               % gasto = ingreso en estado estacionario
o.ex_L = (o.Ld - o.NW)/o.NW;
o.ex_S = (prm.psi*o.Ctot/pS - o.YS)/o.YS;
o.size_S = o.LS/o.NS; o.size_M = o.LM/o.NM;
o.size_all = o.Ld/(o.NS + o.NM);
o.manuf_share = o.YM/(pS*o.YS + o.YM);
% empleo del 10% de establecimientos mas grandes
massS = accumarray(iS(:), mu(:).*pSo(:), [Nz 1]);
massM = accumarray(iM(:), mu(:).*pMo(:), [Nz 1]);
sizes = [LS(:); LM(:)]; mass = [massS; massM];
[sizes, ord] = sort(sizes, 'descend'); mass = mass(ord);
totN = sum(mass); cumN = cumsum(mass);
c = find(cumN >= 0.1*totN, 1); prev = 0; if c > 1, prev = cumN(c - 1); end
o.top10 = (sum(sizes(1:c-1).*mass(1:c-1)) + (0.1*totN - prev)*sizes(c)) / sum(sizes.*mass);
% cierre anual: una idea nueva lleva a no operar en el mismo sector
o.exit_factor = (o.NS*(1 - o.NS) + o.NM*(1 - o.NM))/(o.NS + o.NM);
o.exit = (1 - prm.gamma)*o.exit_factor;
o.r = r; o.w = w; o.pS = pS;
end
