function gr = grillas(prm)
% GRILLAS  Grilla de talento (Pareto truncada) y de riqueza.
[gr.z, gr.masa] = grilla_talento(prm.eta, prm.Nz, prm.s_tail, prm.alpha_theta);
% indice de estado conjunto: columna = iS + (iM-1)*Nz
gr.mu = reshape(gr.masa(:) * gr.masa(:)', [], 1);
t = linspace(0, log(prm.a_max/prm.a_scale + 1), prm.Na)';
gr.a = prm.a_scale * (exp(t) - 1);
end
