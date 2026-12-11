function prm = completar_parametros(prm)
% alpha y theta a partir de alpha + theta y la participacion del capital (AER):
% alpha / (1/eta + alpha + theta) = cap_share
prm.alpha = prm.cap_share * (1/prm.eta + prm.alpha_theta);
prm.theta = prm.alpha_theta - prm.alpha;
end
