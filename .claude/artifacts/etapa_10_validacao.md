# Etapa 10 — Conta guardada no aparelho

Situação: APPROVED em 18/12/2026, pelo responsável.

## O que mudou

- **Contas guardadas:** as contas confirmadas ficam no cofre seguro do sistema, pelo pacote `flutter_secure_storage` (Keychain no macOS e no iOS, armazenamento criptografado no Android). Ficam guardados o e-mail, o sexo, o apelido e a última skin.
- **Senha:** nunca é guardada em texto. Fica só o hash SHA-256 da senha com um sal aleatório de 16 bytes, diferente em cada conta (pacote `crypto`).
- **O que não é guardado:** cadastros que não confirmaram o código.
- **Ao reabrir o app:**
  - as contas continuam entrando;
  - a última skin vem marcada;
  - apelidos e e-mails já usados continuam bloqueados.
- **Contas de teste:** continuam criadas a cada abertura, só no stag.
- **Dados corrompidos:** se o que está guardado estiver ilegível, o jogo ignora e continua funcionando, com as contas de teste.
- **macOS:** usa o Keychain comum (`usesDataProtectionKeychain: false`), que não exige configuração de assinatura no projeto.
- **Limite:** as contas valem só neste aparelho até a etapa 19 (Supabase).

## Testes automatizados

- `auth_account_repository_test`:
  - guarda e restaura a conta e a skin num repositório novo;
  - mantém o apelido bloqueado depois de reabrir;
  - não guarda a senha em texto nem o cadastro pendente;
  - ignora dados corrompidos.
- `auth_password_service_test`: sal diferente por conta e conferência pelo hash.

## Como validar (stag)

1. Rodar o app, criar uma conta nova (apelido, e-mail, senha, Menino ou Menina) e confirmar com o código mostrado.
2. Escolher uma skin diferente da primeira e entrar em SkooLand.
3. Voltar à seleção, voltar ao login e tocar em Fechar.
4. Rodar o app de novo e entrar com o e-mail e a senha da conta nova:
   - o apelido aparece acima da cabeça no mapa;
   - a skin escolhida vem marcada na seleção.
5. Tentar criar outra conta com o mesmo apelido ou o mesmo e-mail: deve dar erro.
6. Tentar entrar com a senha errada: deve dar erro.
7. Repetir o passo 4 com uma conta de teste depois de trocar a skin dela.
