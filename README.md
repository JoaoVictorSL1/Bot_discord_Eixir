# BotJVS

Um bot robusto para Discord desenvolvido em Elixir, focado em consumo de APIs REST e persistência de dados.

## 🚀 Funcionalidades Principais

Este projeto implementa mais de 7 comandos funcionais integrados a diferentes APIs REST:

1.  **GitHub**: `!github <usuario>` (API GitHub).
2.  **Tradução**: `!traduzir <par> <texto>` (API MyMemory).
3.  **Conversão de Moedas**: `!converter <valor> <de> <para>` (API ExchangeRate).
4.  **Endereços**: `!cep <cep>` (API ViaCEP).
5.  **Perfil Inteligente**: `!perfil <nome>` (Agify + Nationalize) - **Com persistência de histórico**.
6.  **Entretenimento**: `!piada` (JokeAPI) e `!conselho` (Advice Slip).
7.  **Persistência JSON**: `!lembrar` e `!lembretes` para gestão de notas pessoais.
8.  **Utilitários**: `!calc` (Calculadora de expressões) e `!sorteio`.

## 🛠️ Requisitos Técnicos Atendidos

- **Framework**: Elixir com Supervisor Tree (`--sup`).
- **Comunicação HTTP**: Utilização da biblioteca **Tesla**.
- **Processamento JSON**: Manipulação via biblioteca **Jason**.
- **Arquitetura**: Organização em 4 módulos principais: `BotJVS`, `BotJVS.Consumer`, `BotJVS.Commands` e `BotJVS.Store`.
- **Segurança**: Credenciais via arquivo `.env`.

## ⚙️ Configuração e Execução

1.  **Dependências**: `mix deps.get`
2.  **Token**: No arquivo `.env`, preencha `BOT_TOKEN=seu_token`
3.  **Executar**: `iex -S mix`
