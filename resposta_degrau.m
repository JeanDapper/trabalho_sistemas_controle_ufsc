num = 0.10526;
den = [0.0864291 0.0845468 0.0089238];

G = tf(num, den);

%% ---------------------------------------
% GRÁFICO 1 – Lugar das raízes
% ----------------------------------------
figure;
rlocus(G);
grid on;
title('Lugar das Raízes da Planta');

%% ---------------------------------------
% GRÁFICO 2 – Resposta ao degrau
% ----------------------------------------
[y, t] = step(G);

figure; hold on; grid on;
plot(t, y, 'b', 'LineWidth', 2);

xlabel('Tempo (s)');
ylabel('Velocidade (rad/s)');
title('Resposta ao degrau da planta');

legend('Planta', 'Location','southeast');
xlim([0 40]);
ylim([-1 12]);

%% ---------------------------------------
% Informações da resposta ao degrau
% ----------------------------------------
info = stepinfo(G)
