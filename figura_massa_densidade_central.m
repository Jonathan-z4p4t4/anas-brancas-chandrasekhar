%% =========================================================================
% FIGURA 3 - Massa vs. Densidade Central para Anãs Brancas
% -------------------------------------------------------------------------
% Autor: Jonathan Joas Zapata Campos
% Manuscrito: RBEF-2026-0244
% Versão: Ajuste final para publicação (sem flecha, etiqueta centralizada)
%
% Descrição:
% Este script gera a Figura 3 do manuscrito, mostrando a relação massa vs.
% densidade central para a sequência de estrelas em equilíbrio hidrostático,
% obtida com a EoS de Chandrasekhar no regime newtoniano.
%
% Características principais da figura:
%   - Escala logarítmica no eixo X (rho_c em g/cm^3)
%   - Escala linear no eixo Y (Massa em M_sun)
%   - Linha horizontal tracejada em M_Ch = 1.44 M_sun (limite assintótico)
%   - Curva sólida representando a sequência de equilíbrio
%   - Marcador (estrela) no valor limite numérico atingido
%   - Anotação centralizada indicando dM/drho_c > 0 na região estável
%
% Requerido: arquivo 'sequencia_estrelas.mat' com a variável 'seq_estrelas'
%   Coluna 1: Massa (em M_sun)
%   Coluna 3: Densidade central (em g/cm^3)
% =========================================================================

clear; clc; close all;
format shortG;

disp('=========================================================');
disp('Figura 3: Massa vs Densidade Central (Saturação Asintótica)');
disp('=========================================================');

%% ------------------------ 1. Carregar dados -------------------------------
load('sequencia_estrelas.mat','seq_estrelas');

Msol  = seq_estrelas(:,1);   % Massa em M_sun
rho_c = seq_estrelas(:,3);   % Densidade central (g/cm^3)

%% ------------------------ 2. Ordenar por densidade -----------------------
[rho_c, idx] = sort(rho_c);
Msol = Msol(idx);

%% ------------------------ 3. Parâmetros físicos --------------------------
% Limite de Chandrasekhar teórico (assintótico) para mu_e = 2
M_Ch = 1.44;   % em unidades de M_sun

% Identifica o valor limite numérico atingido pela grade de integração
[Mmax_num, imax] = max(Msol);
rho_max_num = rho_c(imax);

%% ------------------------ 4. Configuração da figura ----------------------
fig = figure('Color', 'w', ...
             'Units', 'centimeters', ...
             'Position', [2 2 20 14]);

set(gca, 'XScale', 'log');
hold on;

%% ------------------------ 5. Elementos gráficos --------------------------

% --- 5.1. Linha horizontal do limite assintótico M_Ch ---
h_asympt = yline(M_Ch, '--', ...
    'LineWidth', 2.5, ...
    'Color', [0.85 0.33 0.10]);

% --- 5.2. Curva de equilíbrio principal (toda a sequência) ---
h_seq = plot(rho_c, Msol, 'k-', 'LineWidth', 3);

% --- 5.3. Marcador do valor limite numérico atingido ---
h_max = plot(rho_max_num, Mmax_num, 'p', ...
    'MarkerSize', 18, ...
    'MarkerFaceColor', [0.1 0.2 0.8], ...
    'MarkerEdgeColor', 'k', ...
    'LineWidth', 1.5);

%% ------------------------ 6. Anotação da física --------------------------
% Ajustar limites dos eixos ANTES de posicionar textos
xlim([min(rho_c)*0.9  max(rho_c)*1.3]);
ylim([0 M_Ch*1.15]);

% --- 6.1. Etiqueta dM/drho_c > 0 centralizada perto da curva ---
% Posicionamento: numa região onde a curva tem inclinação positiva visível.
% Colocamos na posição (2e7, 0.6) que fica JUNTO à curva na sua parte
% ascendente, sem tampar a curva.
text(2e7, 0.55, ...
    '$\displaystyle\frac{dM}{d\rho_c} > 0$', ...
    'Interpreter', 'latex', ...
    'FontSize', 20, ...
    'Color', [0.1 0.5 0.1], ...
    'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle');

% --- 6.2. Etiqueta do limite de Chandrasekhar ---
text(1.5e4, M_Ch + 0.05, ...
    '$M_{Ch} = 1{,}44\, M_{\odot}$', ...
    'FontSize', 16, ...
    'FontWeight', 'bold', ...
    'Color', [0.85 0.33 0.10], ...
    'Interpreter', 'latex', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'bottom');

%% ------------------------ 7. Formatação dos eixos -------------------------
xlabel('Densidade central $\rho_c$ (g/cm$^3$)', ...
    'FontSize', 18, ...
    'Interpreter', 'latex');
ylabel('Massa $M$ ($M_{\odot}$)', ...
    'FontSize', 18, ...
    'Interpreter', 'latex');

set(gca, 'FontSize', 14, ...
         'FontName', 'Helvetica', ...
         'LineWidth', 1.2, ...
         'TickDir', 'in', ...
         'TickLength', [0.02 0.02], ...
         'XMinorTick', 'on', ...
         'YMinorTick', 'on', ...
         'Box', 'on');

xticks([1e4 1e5 1e6 1e7 1e8 1e9 1e10]);
xticklabels({'10^{4}', '10^{5}', '10^{6}', '10^{7}', '10^{8}', '10^{9}', '10^{10}'});
yticks(0:0.2:1.6);

grid on;
set(gca, 'GridAlpha', 0.3, 'MinorGridAlpha', 0.15);

%% ------------------------ 8. Legenda --------------------------------------
lgd = legend([h_seq, h_max, h_asympt], ...
    {'Sequ\^{e}ncia de equil\''{\i}brio newtoniana', ...
     'Valor limite num\''{e}rico atingido', ...
     'Limite assint\''{o}tico ($M_{Ch} = 1{,}44\, M_{\odot}$)'}, ...
    'Location', 'southeast', ...
    'FontSize', 14, ...
    'Interpreter', 'latex', ...
    'Box', 'off');

%% ------------------------ 9. Exportar em PDF ------------------------------
outPDF = 'Massa_vs_DensidadeCentral_asintotico.pdf';

exportgraphics(fig, outPDF, ...
    'ContentType', 'vector', ...
    'Resolution', 300);

%% ------------------------ 10. Resumo no terminal --------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf('RESULTADOS:\n');
fprintf('=========================================================\n');
fprintf('Valor limite numérico atingido:\n');
fprintf('  M       = %.4f M_sol\n', Mmax_num);
fprintf('  rho_c   = %.2e g/cm^3\n', rho_max_num);
fprintf('\n');
fprintf('Limite teórico (asintótico) de Chandrasekhar:\n');
fprintf('  M_Ch    = %.2f M_sol (para mu_e = 2)\n', M_Ch);
fprintf('\n');
fprintf('Diferença M_num vs M_Ch: %.2f%%\n', 100*(M_Ch-Mmax_num)/M_Ch);
fprintf('\n');
fprintf('Figura salva como: %s\n', outPDF);
fprintf('=========================================================\n');