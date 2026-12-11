function [z, masa] = grilla_talento(eta, Nz, s_tail, alpha_theta)
% GRILLA_TALENTO  Pareto truncada en [1, z_max], z_max = s_tail^(-1/eta).
% Cortes en probabilidad de supervivencia s = Pr(z > corte):
%   una celda para el 70% de abajo (nunca son empresarios), celdas finas entre
%   s = 0.30 y s = 0.002 (empresarios marginales) y 6 celdas en la cola.
% Nodo de cada celda: (E[z^q | celda])^(1/q), q = 1/(1 - alpha - theta),
% que conserva el tamano medio sin restricciones dentro de la celda.
s_hi = 0.30; s_mid = 0.002; n_tail = 6;
q = 1 / (1 - alpha_theta);
n_fine = Nz - 1 - n_tail;
s_fine = logspace(log10(s_hi), log10(s_mid), n_fine + 1);
s_t = logspace(log10(s_mid), log10(s_tail), n_tail + 1);
s = [1, s_fine, s_t(2:end)];
c = s.^(-1/eta);
masa = (s(1:end-1) - s(2:end)) / (1 - s_tail);
e = q - eta;
if abs(e) < 1e-10
    mom = eta * (log(c(2:end)) - log(c(1:end-1)));
else
    mom = eta / e * (c(2:end).^e - c(1:end-1).^e);
end
mom = mom ./ (s(1:end-1) - s(2:end));
z = mom.^(1/q);
end
