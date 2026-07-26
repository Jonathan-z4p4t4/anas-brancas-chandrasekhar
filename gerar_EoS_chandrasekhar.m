%% =========================================================================
% FIGURA 1 - Equação de Estado do Gás de Elétrons Degenerado (Chandrasekhar)
% -------------------------------------------------------------------------
% Autor: Jonathan Joas Zapata Campos
% Manuscrito: RBEF-2026-0244
% Versão: ajuste segundo pareceres (asíntotas cortadas em suas regiões de validade)
%
% Descrição:
% Gera a EoS completa de Chandrasekhar (T=0) e a tabela eos_table.mat usada
% pelos demais programas (sequência de estrelas, M-R, M-rho_c).
% As aproximações politrópicas NR (P ~ rho^5/3) e UR (P ~ rho^4/3) são
% traçadas SOMENTE em suas respectivas regiões de validade (x<1 e x>1).
%
% Saídas:
%   - eos_table.mat  (tabela P(rho) para os demais códigos)
%   - eos_table.csv
%   - EoS_P_vs_rho.pdf (figura publicável)
% =========================================================================

clear; clc; close all;
format shortG;

disp('=========================================================');
disp('EoS de Chandrasekhar (gas de eletrons degenerado, T=0)');
disp('=========================================================');

%% ------------------------ 1. Parâmetros de entrada ------------------------
rho_min = 1e4;    % Densidade mínima (g/cm^3)
rho_max = 1e11;   % Densidade máxima (g/cm^3)
N       = 600;    % Número de pontos na tabela
mu_e    = 2;      % Número de nucleons por elétron (C/O => mu_e = 2)

%% ------------------------ 2. Constantes físicas (cgs) ---------------------
c    = 2.99792458e10;       % cm/s
h    = 6.62607015e-27;      % erg*s
hbar = h/(2*pi);
me   = 9.1093837015e-28;    % g
mu   = 1.66053906660e-24;   % g (unidade de massa atômica)

%% ------------------------ 3. Relações paramétricas em x -------------------
% x = pF/(me c)
% rho(x) = mu_e * mu * (8 pi / 3 h^3) * (me c)^3 * x^3
% P(x)   = (pi me^4 c^5 / 3 h^3) * f(x)
A_rho = mu_e * mu * (8*pi/(3*h^3)) * (me*c)^3;   % rho = A_rho * x^3
A_P   = (pi*me^4*c^5)/(3*h^3);                   % fator de pressão

rho_of_x = @(x) A_rho .* x.^3;
F        = @(x) x.*(2*x.^2 - 3).*sqrt(1 + x.^2) + 3*asinh(x);
P_of_x   = @(x) A_P .* F(x);                     % dyn/cm^2

%% ------------------------ 4. Grade em densidade ---------------------------
rho_grid = logspace(log10(rho_min), log10(rho_max), N).';   % g/cm^3
x_grid   = (rho_grid ./ A_rho).^(1/3);                      % inverte rho(x)
P_grid   = P_of_x(x_grid);                                  % EoS completa

%% ------------------------ 5. Constantes das aproximações ------------------
% Limite não relativista (NR): P = K_NR * rho^(5/3)
K_NR = (hbar^2/(5*me)) * (3*pi^2)^(2/3) * (1/(mu_e*mu)^(5/3));
% Limite ultra-relativista (UR): P = K_UR * rho^(4/3)
K_UR = (hbar*c/4) * (3*pi^2)^(1/3) * (1/(mu_e*mu)^(4/3));

% Densidade de transição (x = 1)  =>  rho_trans = A_rho
rho_trans = A_rho;   % g/cm^3

% ---- AJUSTE SEGUNDO O REVISOR 3 (ponto 6) ----
% Traçar cada assíntota SOMENTE em sua região de validade:
%   NR válida para x < 1  (rho < rho_trans)
%   UR válida para x > 1  (rho > rho_trans)
mask_NR = rho_grid <= rho_trans;   % região não relativista
mask_UR = rho_grid >= rho_trans;   % região ultra-relativista

rho_NR = rho_grid(mask_NR);
P_NR   = K_NR .* rho_NR.^(5/3);

rho_UR = rho_grid(mask_UR);
P_UR   = K_UR .* rho_UR.^(4/3);

%% ------------------------ 6. Salvar tabela EoS ----------------------------
eos.rho  = rho_grid;   % g/cm^3
eos.P    = P_grid;     % dyn/cm^2
eos.x    = x_grid;
eos.mu_e = mu_e;
eos.info = 'EoS Chandrasekhar T=0: P(rho) completa';

eos_table = [rho_grid, P_grid, x_grid];
save('eos_table.mat','eos','eos_table');
writematrix(eos_table,'eos_table.csv');
fprintf('Tabela EoS salva: eos_table.mat / eos_table.csv\n');

%% ------------------------ 7. Figura publicável ----------------------------
fig = figure('Color','w','Units','centimeters','Position',[2 2 20 14]);
hold on;

% EoS completa (curva sólida)
h_full = loglog(rho_grid, P_grid, 'k-', 'LineWidth', 3);

% Assíntota NR (só em x < 1)
h_nr = loglog(rho_NR, P_NR, '--', 'Color', [0.0 0.45 0.74], 'LineWidth', 2.5);

% Assíntota UR (só em x > 1)
h_ur = loglog(rho_UR, P_UR, '--', 'Color', [0.85 0.33 0.10], 'LineWidth', 2.5);

% Linha vertical na transição (x = 1)
h_tr = xline(rho_trans, ':', 'LineWidth', 2, 'Color', [0.4 0.4 0.4]);

set(gca, 'XScale', 'log', 'YScale', 'log');

% Anotação da transição x ~ 1
yl = ylim;
text(rho_trans*1.3, yl(1)*30, '$x \simeq 1$', ...
    'Interpreter', 'latex', 'FontSize', 15, 'Color', [0.3 0.3 0.3]);

%% ------------------------ 8. Eixos e formatação ---------------------------
xlabel('Densidade $\rho$ (g/cm$^3$)', 'FontSize', 18, 'Interpreter', 'latex');
ylabel('Press\~{a}o $P$ (dyn/cm$^2$)', 'FontSize', 18, 'Interpreter', 'latex');

set(gca, 'FontSize', 14, 'FontName', 'Helvetica', ...
         'LineWidth', 1.2, 'TickDir', 'in', ...
         'TickLength', [0.02 0.02], ...
         'XMinorTick', 'on', 'YMinorTick', 'on', 'Box', 'on');

grid on;
set(gca, 'GridAlpha', 0.3, 'MinorGridAlpha', 0.15);

%% ------------------------ 9. Legenda -------------------------------------
lgd = legend([h_full, h_nr, h_ur], ...
    {'EoS completa (Chandrasekhar)', ...
     'Limite n\~{a}o relativista: $P \propto \rho^{5/3}$', ...
     'Limite ultra-relativista: $P \propto \rho^{4/3}$'}, ...
    'Location', 'northwest', ...
    'FontSize', 14, ...
    'Interpreter', 'latex', ...
    'Box', 'off');

%% ------------------------ 10. Exportar PDF -------------------------------
outPDF = 'EoS_P_vs_rho.pdf';
exportgraphics(fig, outPDF, 'ContentType', 'vector', 'Resolution', 300);

fprintf('\nFigura salva como: %s\n', outPDF);
fprintf('Densidade de transição (x=1): rho_trans = %.3e g/cm^3\n', rho_trans);