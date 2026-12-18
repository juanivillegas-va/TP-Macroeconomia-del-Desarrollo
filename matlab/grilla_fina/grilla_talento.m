function [z, masa] = grilla_talento(eta, Nz, s_tail, alpha_theta)
% GRILLA_TALENTO (version con la celda de abajo partida)
% Igual que modelo_base/grilla_talento.m, salvo que el 70% menos talentoso
% (s > 0.30) no va a una sola celda sino a N_BAJO celdas de igual ancho en
% talento. El resto de la grilla (celdas finas entre s = 0.30 y s = 0.002 y
% 6 celdas en la cola) queda igual si Nz se agranda en N_BAJO - 1.
%
% Esta carpeta solo se usa desde correr_transicion_grilla_fina.m, que la
% pone adelante en el path y la saca al terminar. No reemplaza a la original.
N_BAJO = 5;
s_hi = 0.30; s_mid = 0.002; n_tail = 6;
q = 1 / (1 - alpha_theta);
n_fine = Nz - N_BAJO - n_tail;
if n_fine < 2, error('grilla_talento (fina): Nz muy chico para N_BAJO = %d', N_BAJO); end
c_hi = s_hi^(-1/eta);
s_low = linspace(1, c_hi, N_BAJO + 1).^(-eta);            % de 1 a 0.30, igual ancho en talento
s_fine = logspace(log10(s_hi), log10(s_mid), n_fine + 1);
s_t = logspace(log10(s_mid), log10(s_tail), n_tail + 1);
s = [s_low, s_fine(2:end), s_t(2:end)];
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
