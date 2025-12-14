%% ================================================================
%  FUNÇÃO DE TRANSFERÊNCIA DA PLANTA
% ================================================================
num = 0.10526;
den = [0.0864291 0.0845468 0.0089238];
G = tf(num, den);

%% Ganho estático
K = dcgain(G);


%% ================================================================
%  MÉTODO DE ZIEGLER–NICHOLS – CURVA DE REAÇÃO
% ================================================================
[y, t] = step(G);

dy = gradient(y, t);
[~, idx] = max(dy);

t_inf = t(idx);     
y_inf = y(idx);     
slope = dy(idx);  

y_tan = slope*(t - t_inf) + y_inf;

t0 = t_inf - y_inf/slope;
t1 = t_inf + (y(end) - y_inf)/slope;

L = t0;
T = t1 - t0;

fprintf("\n--- PARAMETROS DA CURVA DE REACAO (ZN) ---\n");
fprintf("K  = %.4f\n", K);
fprintf("L  = %.4f s\n", L);
fprintf("T  = %.4f s\n\n", T);


%% ================================================================
%  Aproximação de 1ª Ordem com Atraso
% ================================================================
s = tf('s');
G_fopdt = K * exp(-L*s) / (T*s + 1);
[y_fopdt, t_fopdt] = step(G_fopdt, t(end));


%% ================================================================
%  PID – ZIEGLER–NICHOLS
% ================================================================
Kp_zn = 1.2 * (T / (K * L));
Ti_zn = 2 * L;
Td_zn = 0.5 * L;

Ki_zn = Kp_zn / Ti_zn;
Kd_zn = Kp_zn * Td_zn;

fprintf("--- CONTROLADOR PID (ZN NORMALIZADO) ---\n");
fprintf("Kp = %.4f\n", Kp_zn);
fprintf("Ki = %.4f\n", Ki_zn);
fprintf("Kd = %.4f\n\n", Kd_zn);


%% ================================================================
%  GRÁFICO – PLANTA, RETA TANGENTE E APROXIMAÇÃO
% ================================================================
figure; hold on; grid on;

plot(t, y, 'b', 'LineWidth', 2);              
plot(t, y_tan, '--r', 'LineWidth', 1.5);       
plot(t_fopdt, y_fopdt, '--g', 'LineWidth', 2); 

yline(K, '--m', 'LineWidth', 1.5);         
xline(L, '--k', 'LineWidth', 1.5);          
xline(L+T, '--c', 'LineWidth', 1.5);        

plot(t_inf, y_inf, 'ro', 'MarkerFaceColor','r'); 

xlabel("Tempo (s)");
ylabel("Velocidade (rad/s)");
title("Método de Ziegler-Nichols");

legend("Planta Real", "Reta Tangente", "Aproximação 1ª Ordem", ...
       "Ganho K", "L", "L + T", "Location", "southeast");

xlim([0, 40]);
ylim([-1, 12]);


%% ================================================================
%  MALHA FECHADA – PID ZN
% ================================================================
C_zn = pid(Kp_zn, Ki_zn, Kd_zn);
CL_zn = feedback(C_zn * G, 1);

[y_zn, t_zn] = step(CL_zn);

info_zn = stepinfo(CL_zn);


%% ================================================================
%  CONTROLADOR PID – ITAE 
% ================================================================

tau = L / T;

A_Kp = 0.965;   B_Kp = -0.85;
A_Ti = 0.796;   B_Ti = -0.1465;
A_Td = 0.308;   B_Td = 0.929;

Y_Kp = A_Kp * (tau^B_Kp);
Y_Ti = A_Ti + (tau * B_Ti);
Y_Td = A_Td * (tau^B_Td);

Kp_itae = Y_Kp / K;
Ti_itae = T / Y_Ti;
Td_itae = Y_Td * T;

Ki_itae = Kp_itae / Ti_itae;
Kd_itae = Kp_itae * Td_itae;

fprintf("--- CONTROLADOR PID (ITAE PADRONIZADO) ---\n");
fprintf("Kp = %.6f\n", Kp_itae);
fprintf("Ki = %.6f\n", Ki_itae);
fprintf("Kd = %.6f\n\n", Kd_itae);


%% ================================================================
%  MALHA FECHADA – PID ITAE
% ================================================================
C_itae = pid(Kp_itae, Ki_itae, Kd_itae);
CL_itae = feedback(C_itae * G, 1);

[y_itae, t_itae] = step(CL_itae);


%% ================================================================
%  GRÁFICO - ZN vs. ITAE
% ================================================================
figure; hold on; grid on;

plot(t_zn,   y_zn,   'b', 'LineWidth', 2);
plot(t_itae, y_itae, 'r', 'LineWidth', 2);

xlabel("Tempo (s)");
ylabel("Velocidade (rad/s)");
title("Comparação das Respostas – PID ZN vs. PID ITAE");

legend("PID Ziegler-Nichols", "PID ITAE", "Location", "southeast");

xlim([0 18]);
ylim([0 1.5]);
