#!/bin/bash
# Publica a versão atual em Releases, com o APK anexado. Roda no GitHub, pelo botão de .github/workflows/release.yml.
# O APK vem do ramo `download`, para onde é enviado depois de montado e assinado. Depois de conferir
# o arquivo publicado, apaga o ramo. Se o ramo não existir, não há nada a publicar e ele só avisa.
set -euo pipefail; cd "$(dirname "$0")/.."
V=$(sed -n 's/.*versionName="\([^"]*\)".*/\1/p' app/AndroidManifest.xml); O=$(mktemp -d)
git rev-parse -q --verify origin/download >/dev/null || { echo "Nada a publicar: não há ramo download."; exit 0; }
git show origin/download:Code.apk > "$O/Code.apk"; git show origin/download:Code.apk.sha256 > "$O/Code.apk.sha256"
(cd "$O"; sha256sum -c Code.apk.sha256)
N="O Traço agora se chama **Code**: ícone novo e os temas nativos do VS Code, claro e escuro. Os seis temas de antes continuam.

Ele instala como outro aplicativo. Depois de testar, apague o Traço."
if gh release view "v$V" >/dev/null 2>&1; then gh release upload "v$V" "$O/Code.apk" --clobber
else gh release create "v$V" "$O/Code.apk" --target "$(git rev-parse HEAD)" --title "Code $V" --notes "$N" --latest; fi
mkdir "$O/volta"; gh release download "v$V" -p Code.apk -D "$O/volta"; cmp "$O/Code.apk" "$O/volta/Code.apk"
git push origin --delete download
