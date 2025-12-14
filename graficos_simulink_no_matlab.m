close all;clc;
%% ---------------------------------------
% Rodar o modelo Simulink
% ----------------------------------------
out = sim('teste_simu');

%% =========================================================
% Comparação PID / PI-D / I-PD 
% =========================================================

%% ---------------------------------------
% Saídas da planta
% ----------------------------------------
PID   = out.PID;
PI_D  = out.PI_D;
I_PD  = out.I_PD;

%% ---------------------------------------
% Sinais de controle
% ----------------------------------------
C_PID   = out.C_PID;
C_PI_D  = out.C_PI_D;
C_I_PD  = out.C_I_PD;

%% ---------------------------------------
% Sinais de erro
% ----------------------------------------
E_PID   = out.E_PID;
E_PI_D  = out.E_PI_D;
E_I_PD  = out.E_I_PD;

%% ---------------------------------------
% GRÁFICO 1 – Saída da planta
% ----------------------------------------
figure; hold on; grid on;

plot(PID.Time,  PID.Data,  'b', 'LineWidth', 2);
plot(PI_D.Time, PI_D.Data, 'r', 'LineWidth', 2);
plot(I_PD.Time, I_PD.Data, 'g', 'LineWidth', 2);

xlabel('Tempo (s)');
ylabel('Velocidade (rad/s)');
title('Comparação da saída da planta');

legend('PID','PI–D','I–PD','Location','southeast');
xlim([0 60]);

%% ---------------------------------------
% GRÁFICO 2 – Sinal de controle
% ----------------------------------------
figure; hold on; grid on;

plot(C_PID.Time,  C_PID.Data,  'b', 'LineWidth', 2);
plot(C_PI_D.Time, C_PI_D.Data, 'r', 'LineWidth', 2);
plot(C_I_PD.Time, C_I_PD.Data, 'g', 'LineWidth', 2);

xlabel('Tempo (s)');
ylabel('Sinal de controle (V)');
title('Comparação dos sinais de controle');

legend('PID','PI–D','I–PD','Location','northeast');
xlim([0 60]);

%% ---------------------------------------
% GRÁFICO 3 – Sinal de erro
% ----------------------------------------
figure; hold on; grid on;

plot(E_PID.Time,  E_PID.Data,  'b', 'LineWidth', 2);
plot(E_PI_D.Time, E_PI_D.Data, 'r', 'LineWidth', 2);
plot(E_I_PD.Time, E_I_PD.Data, 'g', 'LineWidth', 2);

xlabel('Tempo (s)');
ylabel('Erro (rad/s)');
title('Comparação do sinal de erro');

legend('PID','PI–D','I–PD','Location','northeast');
xlim([0 60]);

%% =========================================================
% PI-D sem e com estratégia anti-windup
% =========================================================

%% ---------------------------------------
% PI-D SEM anti-windup
% ----------------------------------------
r_pid     = out.r_pid;
u_pid     = out.u_pid;
u_pid_sat = out.u_pid_sat;
y_pid     = out.y_pid;

%% ---------------------------------------
% PI-D COM anti-windup
% ----------------------------------------
peso_acao_i_aw = out.peso_acao_i_aw;

u_pid_aw     = out.u_pid_aw;
u_pid_sat_aw = out.u_pid_sat_aw;
y_pid_aw     = out.y_pid_aw;

%% ---------------------------------------
% GRÁFICO 4 – PI-D SEM anti-windup
% ----------------------------------------
figure; hold on; grid on;

plot(r_pid.Time, r_pid.Data, 'k--', 'LineWidth', 1.5);
plot(y_pid.Time, y_pid.Data, 'b',  'LineWidth', 2);

plot(u_pid.Time,     u_pid.Data,     'r', 'LineWidth', 1.5);
plot(u_pid_sat.Time, u_pid_sat.Data, 'm', 'LineWidth', 1.5);

xlabel('Tempo (s)');
ylabel('Amplitude');
title('PI-D sem estratégia anti-windup');

legend('Referência','Saída', ...
       'Controle (pré-saturação)','Controle (pós-saturação)', ...
       'Location','southeast');

xlim([0 60]);
ylim([-2000 1500]);
%% ---------------------------------------
% GRÁFICO 5 – PI-D COM anti-windup
% ----------------------------------------
figure; hold on; grid on;

plot(r_pid.Time, r_pid.Data, 'k--', 'LineWidth', 1.5);
plot(y_pid_aw.Time, y_pid_aw.Data, 'b', 'LineWidth', 2);

plot(u_pid_aw.Time,     u_pid_aw.Data,     'r', 'LineWidth', 1.5);
plot(u_pid_sat_aw.Time, u_pid_sat_aw.Data, 'm', 'LineWidth', 1.5);

xlabel('Tempo (s)');
ylabel('Amplitude');
title('PI-D com estratégia anti-windup');

legend('Referência','Saída', ...
       'Controle (pré-saturação)','Controle (pós-saturação)', ...
       'Location','southeast');

xlim([0 60]);
ylim([-400 900]);
%% ---------------------------------------
% GRÁFICO 6 – Comparação das saídas
% ----------------------------------------
figure; hold on; grid on;

plot(r_pid.Time, r_pid.Data, 'k--', 'LineWidth', 1.5);
plot(y_pid.Time,    y_pid.Data,    'b', 'LineWidth', 2);
plot(y_pid_aw.Time, y_pid_aw.Data, 'r', 'LineWidth', 2);

xlabel('Tempo (s)');
ylabel('Saída do sistema');
title('Comparação da saída do sistema – PI-D');

legend('Referência','Sem anti-windup','Com anti-windup','Location','southeast');
xlim([0 60]);
ylim([-10 1300]);

%% ---------------------------------------
% GRÁFICO 7 – Peso da ação integral
% ----------------------------------------
figure; hold on; grid on;

plot(r_pid.Time, ones(size(r_pid.Time)), ...
     'b', 'LineWidth', 2);

plot(peso_acao_i_aw.Time, peso_acao_i_aw.Data, ...
     'r', 'LineWidth', 2);

xlabel('Tempo (s)');
ylabel('Peso da ação integral');
title('Comparação dos pesos da ação integral');

legend('Peso sem anti-windup', ...
       'Peso com anti-windup', ...
       'Location','southeast');

xlim([0 60]);
ylim([-0.05 1.05]);

