function D = descomponer(prm, gr, A)
% DESCOMPONER  Separa la perdida de PTF de cada sector en sus dos canales, como
% en la figura 4 de BKS (2011), para un anio (o un estado estacionario) A.
%
%   TFP      PTF observada del sector.
%   TFP_cap  PTF si se reparte eficientemente el capital y el trabajo del sector
%            entre los MISMOS empresarios activos (mismo capital y trabajo totales).
%            TFP_cap - TFP = mala asignacion del capital.
%   TFP_tal  PTF si, con la MISMA cantidad de empresarios, operan los mas
%            talentosos de la poblacion y el capital se reparte eficientemente.
%            TFP_tal - TFP_cap = mala seleccion de quien opera.
%
% Con rendimientos decrecientes y = z k^alpha l^theta, el reparto eficiente de
% K y L entre empresarios de talento z_i (masa m_i) da k_i, l_i proporcionales
% a z_i^q, q = 1/(1 - alpha - theta), y el producto bruto del sector es
%   (sum_i m_i z_i^q)^(1 - alpha - theta) * K^alpha * L^theta.
% Al producto se le resta el costo fijo de los N empresarios, como en medidas.m,
% y la PTF se mide igual: Y / (K^(1/3) (L + N)^(2/3)).
%
% Para la seleccion se usa la distribucion de talento de cada sector en toda la
% poblacion (la Pareto truncada de la grilla) y se toman los N de mas talento.
% Como los talentos de los dos sectores son independientes y los empresarios son
% pocos, ignorar que alguien no puede operar en los dos sectores es inocuo.
al = prm.alpha; th = prm.theta;
q = 1/(1 - al - th);
z = gr.z(:);
masa = gr.masa(:);
sec = {'S', 'M'};
kap = [prm.kappa_S, prm.kappa_M];
for s = 1:2
    j = sec{s};
    m = sum(A.(['m' j]), 1)';                 % masa de empresarios activos por talento
    K = A.(['K' j]); L = A.(['L' j]); N = sum(m);
    Y = A.(['Y' j]);
    tfp = @(y) y / (K^(1/3) * (L + N)^(2/3));
    % 1) mismos empresarios, capital y trabajo eficientes
    Ycap = sum(m .* z.^q)^(1 - al - th) * K^al * L^th - kap(s)*N;
    % 2) los N mas talentosos de la poblacion
    [zs, ord] = sort(z, 'descend'); ms = masa(ord);
    acum = cumsum(ms);
    tom = min(ms, max(N - (acum - ms), 0));    % masa que se toma de cada nodo
    Ytal = sum(tom .* zs.^q)^(1 - al - th) * K^al * L^th - kap(s)*N;
    D.(['TFP_' j])     = tfp(Y);
    D.(['TFP_' j '_cap']) = tfp(Ycap);
    D.(['TFP_' j '_tal']) = tfp(Ytal);
    D.(['N' j]) = N;
end
end
