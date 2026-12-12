#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Gflow: instalando o agente e a pasta de saída."

if ! command -v gflow >/dev/null 2>&1; then
  echo "Erro: o CLI gflow não está instalado."
  echo "Instale primeiro com: uv tool install gflow-cli"
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Erro: o python3 não está instalado."
  echo "O gflow-rotate precisa do Python 3. No macOS, instale as Command Line Tools com: xcode-select --install"
  exit 1
fi

# Instala o gflow-rotate ao lado do gflow quando a pasta permite,
# assim ele já cai no mesmo PATH que o gflow usa.
GFLOW_BIN="$(command -v gflow)"
GFLOW_DIR="$(cd "$(dirname "$GFLOW_BIN")" && pwd)"
if [ -w "$GFLOW_DIR" ]; then
  BIN_DIR="$GFLOW_DIR"
else
  BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
fi
mkdir -p "$BIN_DIR"
cp "$REPO_DIR/bin/gflow-rotate" "$BIN_DIR/gflow-rotate"
chmod 755 "$BIN_DIR/gflow-rotate"

# Pasta de Downloads da pessoa. No Linux, respeita o XDG.
if command -v xdg-user-dir >/dev/null 2>&1; then
  DOWNLOADS="$(xdg-user-dir DOWNLOAD)"
else
  DOWNLOADS="$HOME/Downloads"
fi

if [ -z "$DOWNLOADS" ] || [ "$DOWNLOADS" = "$HOME" ]; then
  DOWNLOADS="$HOME/Downloads"
fi

OUT_DIR="$DOWNLOADS/Flow"
mkdir -p "$OUT_DIR/images" "$OUT_DIR/videos" "$OUT_DIR/audio" "$OUT_DIR/legendas" "$OUT_DIR/montagens"

# Pasta de configuração do gflow, igual à que o CLI usa.
case "$(uname -s)" in
  Darwin)
    GFLOW_HOME="$HOME/Library/Application Support/gflow-cli"
    ;;
  Linux)
    GFLOW_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/gflow-cli"
    ;;
  *)
    echo "Erro: este instalador funciona no macOS e no Linux."
    echo "No Windows, siga o passo a passo manual do README."
    exit 1
    ;;
esac

mkdir -p "$GFLOW_HOME"
ENV_FILE="$GFLOW_HOME/.env"
touch "$ENV_FILE"

TMP_FILE="$(mktemp)"
awk -v value="$OUT_DIR" '
  BEGIN { done = 0 }
  /^GFLOW_CLI_OUTPUT_DIR=/ {
    print "GFLOW_CLI_OUTPUT_DIR=\"" value "\""
    done = 1
    next
  }
  { print }
  END {
    if (!done) print "GFLOW_CLI_OUTPUT_DIR=\"" value "\""
  }
' "$ENV_FILE" > "$TMP_FILE"
mv "$TMP_FILE" "$ENV_FILE"

# Instala o agente no OpenCode. Se já existir, guarda backup.
AGENT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents"
mkdir -p "$AGENT_DIR"
AGENT_FILE="$AGENT_DIR/gflow.md"

if [ -f "$AGENT_FILE" ]; then
  BACKUP="$AGENT_FILE.bak.$(date +%Y%m%d%H%M%S)"
  cp "$AGENT_FILE" "$BACKUP"
  echo "Agente antigo guardado em: $BACKUP"
fi

cp "$REPO_DIR/opencode/agents/gflow.md" "$AGENT_FILE"

echo
echo "Pronto."
echo "Agente instalado em: $AGENT_FILE"
echo "Troca de contas instalada em: $BIN_DIR/gflow-rotate"
echo "Saída configurada em: $OUT_DIR"
echo
if ! printf '%s' ":$PATH:" | grep -q ":$BIN_DIR:"; then
  echo "Atenção: $BIN_DIR não está no PATH deste terminal."
  echo 'Adicione esta linha no seu ~/.zshrc ou ~/.bashrc:'
  echo "  export PATH=\"$BIN_DIR:\$PATH\""
  echo "Depois feche e abra o terminal."
  echo
fi
echo "Agora cadastre uma ou mais contas, no terminal:"
echo "  gflow-rotate --setup"
echo
echo "Depois abra o OpenCode e digite: gflow"
