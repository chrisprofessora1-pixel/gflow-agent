# Gflow

Agente de imagem e vídeo para o Google Flow, feito para o OpenCode.

Ele não é um gerador próprio. Ele conversa com você, confere a conta e os créditos, monta o comando e usa o [gflow-cli](https://github.com/ffroliva/gflow-cli) para gerar imagem, vídeo, narração e legenda.

## O que ele faz

- Imagem no Nano Banana e no Imagen.
- Vídeo no Veo e no Omni.
- Imagem para vídeo, vídeo com referência, extensão de cena e upscale.
- Narração, transcrição, legenda queimada e montagem de clipes.
- Confere o saldo antes de gastar crédito e só gera depois do seu sim.
- Troca de conta sozinho quando o saldo acaba, a sessão cai ou uma geração trava.

## O que você precisa

- macOS, Linux ou Windows.
- [gflow-cli](https://github.com/ffroliva/gflow-cli) instalado.
- Python 3.8 ou mais novo, para o comando de troca de contas.
- Uma conta Google com acesso ao Flow. Podem ser várias contas.
- [OpenCode](https://opencode.ai) instalado.

## Instalar no macOS ou Linux

```bash
uv tool install gflow-cli

git clone https://github.com/chrisprofessora1-pixel/gflow-agent.git
cd gflow-agent
bash install.sh
```

Se você ainda não tem o `uv`:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

## Instalar no Windows

No PowerShell:

```powershell
uv tool install gflow-cli

git clone https://github.com/chrisprofessora1-pixel/gflow-agent.git
cd gflow-agent
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Se você ainda não tem o `uv`:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

O `install.ps1` acha a pasta Downloads real do Windows, inclusive quando o OneDrive redireciona. Se a pasta estiver em outro lugar, ele usa o caminho do sistema.

## O que o instalador faz

Ele funciona igual em todos:

1. Cria a pasta `Flow` dentro dos seus Downloads.
2. Aponta `GFLOW_CLI_OUTPUT_DIR` para essa pasta no `.env` do gflow.
3. Copia o agente para `~/.config/opencode/agents/gflow.md`. No Windows, é `%USERPROFILE%\.config\opencode\agents\gflow.md`.
4. Instala o `gflow-rotate` na mesma pasta do `gflow`, quando ela permite. Se não, usa `~/.local/bin`. No Windows, cria `gflow-rotate.cmd` e adiciona a pasta ao PATH.
5. Guarda um backup se você já tinha um agente com esse nome.

## Login e contas

Rode no terminal, seja bash, zsh ou PowerShell:

```bash
gflow-rotate --setup
```

Ele mostra os perfis que já existem e abre o Chrome para cada conta nova. Faça o login normalmente. A senha e o código ficam só no Chrome. O `gflow-rotate` não vê nada disso.

Para cadastrar uma conta por vez:

```bash
gflow-rotate --login conta1
gflow-rotate --login conta2
```

Conferir contas, sessão e saldo:

```bash
gflow-rotate --status
```

## Várias contas com troca automática

O `gflow-rotate` faz o mesmo que o `gflow`, mas escolhe a conta sozinho e troca quando:

- o saldo de créditos acaba;
- a sessão do Google cai;
- uma imagem ou um vídeo trava e passa do tempo.

Gerar:

```bash
gflow-rotate image t2i "praia ao amanhecer" --aspect 9:16 --json
gflow-rotate video t2v "um barco no mar" --duration 8 --max-credits 30 --json
```

A ordem da lista é a ordem de uso. Para mudar, edite `~/.config/gflow-rotate/config.json` e coloque os nomes na ordem que você quer. No Windows, o arquivo fica em `%APPDATA%\gflow-rotate\config.json`.

No mesmo arquivo, `timeouts.image` e `timeouts.video` dizem quantos segundos esperar antes de considerar que travou. O padrão é 420 para imagem e 1800 para vídeo.

O que ele não faz:

- Créditos são por conta Google. Vários perfis do mesmo Gmail dividem o mesmo saldo. O `--status` avisa quando isso acontece.
- Ele não troca de conta quando o comando tem `--project`, personagem, `image upload`, `video extend`, `video upscale`, `movie` ou `run`, porque esses itens existem só na conta onde foram criados.
- `image upload` guarda a imagem em uma conta. Para gerar em outra, use `--ref` com o arquivo local, que o gflow sobe de novo na conta escolhida.
- Ele não troca de conta quando você passa `--profile` na mão.
- Em vídeo, se o tempo estourar, ele para e avisa. O vídeo pode ter sido cobrado, então confira o projeto no Flow antes de repetir.
- Se uma imagem travar, ele tenta outra conta e pode sair uma imagem duplicada. Imagem não gasta crédito, só cota diária.

Para limpar as esperas depois de uma falha:

```bash
gflow-rotate --reset
```

O histórico fica em `~/.config/gflow-rotate/rotate.log`.

## Usar

Abra o OpenCode e digite `gflow` junto com o pedido. Exemplos:

```text
gflow, faz uma imagem 9:16 de uma professora sorrindo numa sala clara
gflow, anima essa foto em um vídeo de 8 segundos
gflow, faz um vídeo 16:9 de 10 segundos com esse personagem
gflow, qual é o meu saldo de créditos?
```

Ele pergunta o que falta, mostra o custo e só gera depois do seu sim.

Por baixo, o agente usa o `gflow-rotate`. Você não precisa digitar `gflow` nem escolher conta. Se quiser usar o comando direto, os exemplos da seção de várias contas funcionam.

## Onde ficam os arquivos

No macOS e no Linux:

- Imagem: `~/Downloads/Flow/images/<data>/`
- Vídeo: `~/Downloads/Flow/videos/<data>/`
- Áudio: `~/Downloads/Flow/audio/`
- Legendas: `~/Downloads/Flow/legendas/`
- Montagens: `~/Downloads/Flow/montagens/`

No Windows:

- Imagem: `%USERPROFILE%\Downloads\Flow\images\<data>\`
- Vídeo: `%USERPROFILE%\Downloads\Flow\videos\<data>\`
- Áudio: `%USERPROFILE%\Downloads\Flow\audio\`
- Legendas: `%USERPROFILE%\Downloads\Flow\legendas\`
- Montagens: `%USERPROFILE%\Downloads\Flow\montagens\`

O instalador grava o caminho em `GFLOW_CLI_OUTPUT_DIR`, no `.env` da pasta de configuração do gflow. Se quiser mudar de pasta, edite essa linha.

## O que nunca vai para este repositório

- Conta Google, e-mail, cookies ou perfil do Chrome.
- Banco `gflow.db` e histórico de gerações.
- `.env` com caminho pessoal.
- Configuração local do `gflow-rotate`, com nomes de perfil e esperas.
- Arquivos gerados na pasta Downloads.

O agente não tem conta configurada. Ele usa as contas que estiverem logadas na máquina de quem instalou. Cada pessoa faz o login das próprias contas no Chrome, pelo `gflow-rotate --setup`.

## Segurança

O gflow abre um Chrome real com a sua sessão. Rode só na sua máquina. Nunca cole cookies, tokens ou dados de sessão em um prompt. Se o Google marcar a sessão como atividade incomum, pare e espere esfriar.

Se for usar com alunos, crie contas dedicadas ao Flow. Não use sua conta pessoal e não compartilhe a mesma conta com várias pessoas ao mesmo tempo. O Google pode pedir confirmação de identidade e a sessão cai. Automatizar o Flow pode ir contra os termos do Google, então use contas que você aceitaria perder.

O `gflow-rotate` guarda só os nomes dos perfis e o estado das esperas. Ele não guarda senha, cookie ou token.

## Windows, instalação manual

Se preferir não rodar o `install.ps1`:

1. Instale o CLI com `uv tool install gflow-cli`.
2. Crie a pasta `%USERPROFILE%\Downloads\Flow`.
3. Crie ou edite `%LOCALAPPDATA%\gflow-cli\.env` com esta linha, usando barra normal:

   ```text
   GFLOW_CLI_OUTPUT_DIR="C:/Users/SEU_USUARIO/Downloads/Flow"
   ```

4. Copie `opencode\agents\gflow.md` para `%USERPROFILE%\.config\opencode\agents\gflow.md`.
5. Copie `bin\gflow-rotate` para `%USERPROFILE%\.local\bin\gflow-rotate.py`.
6. Crie `%USERPROFILE%\.local\bin\gflow-rotate.cmd` com estas duas linhas:

   ```bat
   @echo off
   py -3 "%USERPROFILE%\.local\bin\gflow-rotate.py" %*
   ```

7. Adicione `%USERPROFILE%\.local\bin` ao PATH do usuário.
8. Cadastre as contas com `gflow-rotate --setup`.

## Créditos

O CLI é do projeto [gflow-cli](https://github.com/ffroliva/gflow-cli), de ffroliva. Este repositório é só o agente e o instalador.

## Licença

MIT. Use, adapte e compartilhe mantendo o aviso de copyright.
