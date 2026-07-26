# Estrutura e estabilidade de anãs brancas no regime newtoniano

Códigos MATLAB associados ao artigo:

**"Equilíbrio hidrostático e estabilidade radial de anãs brancas no regime newtoniano"**
Jonathan Joas Zapata Campos — Revista Brasileira de Ensino de Física (RBEF), 2026.

## Descrição

Este repositório contém os códigos numéricos utilizados para resolver as equações de
estrutura estelar no regime newtoniano, acopladas à equação de estado (EoS) relativística
de Chandrasekhar para um gás de elétrons degenerado a temperatura zero, e para gerar
todas as figuras do artigo.

## Requisitos

- MATLAB (R2020a ou superior recomendado, pela função `exportgraphics`)

## Ordem de execução

Os códigos devem ser executados na seguinte ordem:

1. **`01_gerar_EoS_Chandrasekhar.m`**
   Gera a equação de estado de Chandrasekhar e salva a tabela `eos_table.mat`.
   Também produz a Figura 1 (EoS: pressão vs. densidade).

2. **`02_sequencia_estrelas.m`**
   Lê `eos_table.mat`, resolve as equações de estrutura estelar via Runge–Kutta de
   4ª ordem para uma família de densidades centrais e salva a tabela
   `sequencia_estrelas.mat` com as colunas [Massa (M_sun), Raio (km), Densidade central (g/cm^3)].

3. **`03_figura_massa_raio.m`**
   Lê `sequencia_estrelas.mat` e gera a Figura 2 (relação massa–raio),
   comparando com dados observacionais.

4. **`04_figura_massa_densidade_central.m`**
   Lê `sequencia_estrelas.mat` e gera a Figura 3 (massa vs. densidade central).

## Parâmetros numéricos

- Sistema de unidades: CGS
- Constante gravitacional: G = 6.673 × 10⁻⁸ cm³ g⁻¹ s⁻²
- Massa solar: M_sun = 1.9891 × 10³³ g
- Parâmetro de composição: μ_e = 2 (anãs brancas de carbono–oxigênio)
- Faixa de densidades centrais: ρ_c ∈ [10⁴, 2×10¹⁰] g/cm³
- Passo radial: Δr = 10⁴ cm
- Método de integração: Runge–Kutta de 4ª ordem

## Dados observacionais (Figura 2)

Os dados observacionais de massa e raio foram compilados de:
- Holberg, Oswalt & Barstow (2012), AJ 143, 68
- Bond et al. (2017), ApJ 840, 70 (valor refinado de Sirius B)

## Licença

Este projeto está licenciado sob a Licença MIT.

## Como citar
Se você utilizar estes códigos, por favor cite o artigo e o repositório:

Zapata Campos, J. J. (2026). Estrutura e estabilidade de anãs brancas no regime
newtoniano [Código MATLAB]. Zenodo. https://doi.org/10.5281/zenodo.21587376
Se você utilizar estes códigos, por favor cite o artigo e o repositório
(DOI do Zenodo será adicionado após o arquivamento).
