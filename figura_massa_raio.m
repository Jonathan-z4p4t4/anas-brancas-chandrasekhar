%% =========================================================================
% FIGURA 2 - Relação Massa-Raio para Anãs Brancas
% -------------------------------------------------------------------------
% Autor: Jonathan Joas Zapata Campos
% Manuscrito: RBEF-2026-0244
% Versão: curva teórica + dados observacionais com barras de erro
%
% Fontes dos dados observacionais (massas e raios, com incertezas):
%   - Holberg, Oswalt & Barstow (2012), AJ 143, 68 (Tabela 3): 11 sistemas DA
%   - Bond et al. (2017), ApJ 840, 70: valor refinado de Sirius B
%
% Requerido: 'sequencia_estrelas.mat'
%   Coluna 1: Massa (M_sun); Coluna 2: Raio (km); Coluna 3: rho_c (g/cm^3)
% =========================================================================

clear; clc; close all;
format shortG;

disp('=========================================================');
disp('Figura 2: Relacao Massa-Raio (teorica + observacional)');
disp('=========================================================');

%% ------------------------ 1. Carregar sequência teórica -------------------
load('sequencia_estrelas.mat','seq_estrelas');
Msol = seq_estrelas(:,1);    % Massa em M_sun
Rkm  = seq_estrelas(:,2);    % Raio em km

[Rkm, idx] = sort(Rkm);
Msol = Msol(idx);

%% ------------------------ 2. Dados observacionais -------------------------
% Massas e raios em unidades solares, com incertezas (1-sigma).
% R convertido para km com R_sun = 6.957e5 km.
% Fontes: Holberg et al. (2012) Tab. 3; Sirius B de Bond et al. (2017).

R_sun_km = 6.957e5;   % km

% Nome            M(M_sun)  sM     R(R_sun)   sR
obs = {
 'Sirius B',       1.018,  0.011,  0.008098, 0.000046;  % Bond et al. 2017
 '40 Eri B',       0.510,  0.036,  0.0135,   0.0008;    % Holberg 2012
 '\epsilon Ret B', 0.620,  0.056,  0.0133,   0.0006;
 'WD 1105-048',    0.450,  0.094,  0.0133,   0.0026;
 'WD 1143+321',    0.710,  0.072,  0.0149,   0.0010;
 'HZ 43',          0.800,  0.250,  0.0171,   0.0047;
 'WD 1327-083',    0.530,  0.079,  0.0141,   0.00085;
 'CD-38 10980',    0.680,  0.016,  0.0127,   0.0028;
 'WD 1706+332',    0.540,  0.085,  0.0125,   0.0010;
 'WD 1716+020',    0.650,  0.080,  0.0151,   0.0015;
 'WD 1743-132',    0.460,  0.110,  0.0129,   0.0018;
 'WD 2341+322',    0.560,  0.053,  0.0124,   0.0007;
};

obs_M   = cell2mat(obs(:,2));               % M_sun
obs_sM  = cell2mat(obs(:,3));               % sigma_M
obs_R   = cell2mat(obs(:,4)) * R_sun_km;    % km
obs_sR  = cell2mat(obs(:,5)) * R_sun_km;    % sigma_R (km)

%% ------------------------ 3. Configuração da figura ----------------------
fig = figure('Color','w','Units','centimeters','Position',[2 2 20 14]);
hold on;

%% ------------------------ 4. Elementos gráficos --------------------------

% --- 4.1. Curva teórica (Chandrasekhar) ---
h_teo = plot(Rkm, Msol, 'k-', 'LineWidth', 3);

% --- 4.2. Dados observacionais com barras de erro ---
h_obs = errorbar(obs_R, obs_M, obs_sM, obs_sM, obs_sR, obs_sR, ...
    'o', ...
    'MarkerSize', 9, ...
    'MarkerFaceColor', [0.85 0.33 0.10], ...
    'MarkerEdgeColor', 'k', ...
    'Color', [0.30 0.30 0.30], ...
    'LineWidth', 1.1, ...
    'CapSize', 5);

%% ------------------------ 5. Eixos e formatação --------------------------
xlabel('Raio $R$ (km)', 'FontSize', 18, 'Interpreter', 'latex');
ylabel('Massa $M$ ($M_{\odot}$)', 'FontSize', 18, 'Interpreter', 'latex');

set(gca, 'FontSize', 14, 'FontName', 'Helvetica', ...
         'LineWidth', 1.2, 'TickDir', 'in', ...
         'TickLength', [0.02 0.02], ...
         'XMinorTick', 'on', 'YMinorTick', 'on', 'Box', 'on');

xlim([0 max(Rkm)*1.05]);
ylim([0 1.55]);

grid on;
set(gca, 'GridAlpha', 0.3, 'MinorGridAlpha', 0.15);

%% ------------------------ 6. Legenda -------------------------------------
lgd = legend([h_teo, h_obs], ...
    {'Curva te\''{o}rica (Chandrasekhar)', ...
     'Dados observacionais (com incertezas)'}, ...
    'Location', 'northeast', ...
    'FontSize', 15, ...
    'Interpreter', 'latex', ...
    'Box', 'off');

%% ------------------------ 7. Exportar PDF --------------------------------
outPDF = 'Massa_vs_Raio_obs.pdf';
exportgraphics(fig, outPDF, 'ContentType', 'vector', 'Resolution', 300);

%% ------------------------ 8. Resumo no terminal --------------------------
fprintf('\n=========================================================\n');
fprintf('Dados observacionais plotados (%d estrelas):\n', size(obs,1));
fprintf('=========================================================\n');
for k = 1:size(obs,1)
    fprintf('  %-14s  M = %.3f ± %.3f M_sol   R = %.0f ± %.0f km\n', ...
        obs{k,1}, obs_M(k), obs_sM(k), obs_R(k), obs_sR(k));
end
fprintf('\nFigura salva como: %s\n', outPDF);
fprintf('=========================================================\n');