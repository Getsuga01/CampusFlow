#!/usr/bin/env bash
# Gera o index.html (arquivo único, pronto para abrir no navegador)
# concatenando as partes ordenadas em src/.
set -e
cd "$(dirname "$0")"
cat src/*.html > index.html
echo "OK — index.html gerado ($(wc -c < index.html) bytes)"
