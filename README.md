# Aquário — CMP2304 | AED 06

Aplicativo Flutter para gerenciar registros de aquário em memória.

Cada registro tem três campos obrigatórios: **Espécie**, **Origem** e **Tanque**.

## Funcionalidades
1. **Listagem** — registros em lista, com Espécie como título e Origem/Tanque como informações complementares.
2. **Cadastro** — botão "Novo" abre o formulário e salva um novo registro.
3. **Edição** — tocar em um registro abre o formulário preenchido; ao salvar, o registro é substituído (sem duplicar).
4. **Exclusão** — ícone de lixeira remove o registro (com confirmação).
5. **Validação** — impede salvar campos vazios ou só com espaços; a lista é atualizada com `setState` após cada operação.

Tecnologias: lista em memória, `StatefulWidget`, `setState` e `Navigator` (navegação entre telas).

Exemplo de teste: Espécie: Guppy; Origem: Brasil; Tanque: T1.

## Como executar
```bash
flutter pub get
flutter run
```
