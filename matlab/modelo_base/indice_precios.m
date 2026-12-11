function P = indice_precios(prm, pS)
% Indice de precios del consumo Cobb-Douglas (epsilon = 1).
P = pS^prm.psi / (prm.psi^prm.psi * (1 - prm.psi)^(1 - prm.psi));
end
