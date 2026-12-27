#!/bin/bash
# Provisório: publica nas releases os APKs das versões 1.1 a 1.3, que ficavam no ramo download (já apagado).
set -euo pipefail; O=$(mktemp -d)
git fetch -q origin 0691fe738d4b44e6ea7c6fc63e1314fc996ae5ad
# antiga <versão> <commit do APK> <commit do código> <sha256> <notas>
antiga() {
  local d=$O/$1; mkdir -p "$d/volta"; git show "$2:Traco.apk" > "$d/Traco.apk"; echo "$4  $d/Traco.apk" | sha256sum -c
  if gh release view "v$1" >/dev/null 2>&1; then gh release upload "v$1" "$d/Traco.apk" --clobber; gh release edit "v$1" --notes "$5" --latest=false
  else gh release create "v$1" "$d/Traco.apk" --target "$3" --title "Traço $1" --notes "$5" --latest=false; fi
  gh release download "v$1" -p Traco.apk -D "$d/volta"; cmp "$d/Traco.apk" "$d/volta/Traco.apk"
}
antiga 1.1 472d967752b513b8efdabcaf7ee468fd828c800c 75b9024d11d4979b9df9d7fa8b150c28aaeece3e ee894558198e772909d4928b9710983472194c2ea3c8102c0ca906ecf990b8b9 \
  "$(gh release view v1.1 --json body -q .body | tr -d '\r' | sed 's#^\*\*\[Baixar o Traco.apk\](.*)\*\* (\(.*\))$#O **Traco.apk** está nos arquivos abaixo (\1).#')"
antiga 1.2 ae4c5c864622b982269793181cdb3fcc4d1c268f 226fc56ee35b76bd2e0d27f953397c02aa0f7c6b d081aeef86827d045db6b9cdebf3c69de6e8e349aaf3007df51d3c35ee49d7fa \
  "Markdown escrito direto no texto formatado: toque em qualquer ponto e escreva."
antiga 1.3 0691fe738d4b44e6ea7c6fc63e1314fc996ae5ad 5625034463cda64a3bacaccf2ed6d5c63e83c13c cc7c45359c1fb30f8ea2d01e6520569cebc49531a632262a9fa198e64c368c87 \
  "Diagramas Mermaid desenhados no meio do Markdown, nas cores do tema."
