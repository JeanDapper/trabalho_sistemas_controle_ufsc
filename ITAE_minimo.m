num = 0.10526;
den = [0.0864291 0.0845468 0.0089238];
G = tf(num, den);

%% ---------------------------------------
% PID ITAE 
% ----------------------------------------
K  = 11.7954;
L  = 0.6890;
T  = 11.4201;

tau = L / T;

% Coeficientes A e B da tabela ITAE (PID)
A_Kp = 0.965;   B_Kp = -0.85;
A_Ti = 0.796;   B_Ti = -0.1465;
A_Td = 0.308;   B_Td = 0.929;

% Cálculo dos fatores Y
Y_Kp = A_Kp * (tau^B_Kp);
Y_Ti = A_Ti + (tau * B_Ti);
Y_Td = A_Td * (tau^B_Td);

% Ganhos PID
Kp = Y_Kp / K;
Ti = T / Y_Ti;
Td = Y_Td * T;

Ki = Kp / Ti;
Kd = Kp * Td;

fprintf("--- CONTROLADOR PID (ITAE Padronizado) ---\n");
fprintf("Kp = %.6f\n", Kp);
fprintf("Ti = %.6f\n", Ki);
fprintf("Td = %.6f\n\n", Kd);

%% ---------------------------------------
% Malha Fechada com PID ITAE
% ----------------------------------------
C = pid(Kp, Ki, Kd);
CL = feedback(C * G, 1);

[ypid, tpid] = step(CL);

figure; hold on; grid on;
plot(tpid, ypid, 'b', 'LineWidth', 2);
xlabel('Tempo (s)');
ylabel('Velocidade (rad/s)');
title('Resposta ao Degrau - Controlador PID ITAE');
legend('PID ITAE', 'Location', 'southeast');
xlim([0 1.5*max(tpid)]);