num = 0.10526;
den = [0.0864291 0.0845468 0.0089238];
G = tf(num, den);

K = dcgain(G);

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

fprintf("\n--- PARAMETROS DA CURVA DE REACAO ---\n");
fprintf("K  = %.4f\n", K);
fprintf("L  = %.4f s\n", L);
fprintf("T  = %.4f s\n\n", T);


s = tf('s');
G_aprox = K * exp(-L*s) / (T*s + 1);

[y_aprox, t_aprox] = step(G_aprox, t(end));


Kp = 1.2 * (T / (K * L));
Ti = 2 * L;
Td = 0.5 * L;

Ki = Kp / Ti;
Kd = Kp * Td;

fprintf("--- CONTROLADOR PID (ZN NORMALIZADO) ---\n");
fprintf("Kp = %.4f\n", Kp);
fprintf("Ti = %.4f\n", Ti);
fprintf("Td = %.4f\n\n", Td);


figure; hold on; grid on;

plot(t, y, 'b', 'LineWidth', 2);  
plot(t_aprox, y_aprox, 'g', 'LineWidth', 2); 
plot(t, y_tan, '--r', 'LineWidth', 1);        
yline(K, '--m', 'LineWidth', 1);              
xline(L, '--k', 'LineWidth', 1);              
xline(L+T, '--', 'Color', [0.6 0.3 0], 'LineWidth', 1);
        

plot(t_inf, y_inf, 'ro', 'MarkerFaceColor','r');

xlabel("Tempo (s)");
ylabel("Velocidade (rad/s)");
title("Método de Ziegler-Nichols");

legend("Planta Real", ...
       "Aproximação 1ª Ordem", ...
       "Reta Tangente", ...
       "Ganho K", ...
       "L", ...
       "L + T",...
       "Location", "southeast");


%% Limites nos eixos
xlim([0, 40]);
ylim([-1, 12]);

%% ---------------------------------------
% Malha Fechada com PID
% ----------------------------------------
C = pid(Kp, Ki, Kd);
CL = feedback(C*G, 1);

[ypid, t] = step(CL);
figure; hold on; grid on;

plot(t, ypid, 'b', 'LineWidth', 2);             
xlabel("Tempo (s)");
ylabel("Velocidade (rad/s)");
title("Resposta ao Degrau com PID (ZN)");

legend("Controle da planta", ...
      "Location", "southeast");
xlim([0, 18]);
ylim([0, 1.5]);


info = stepinfo(CL)
