#!/bin/bash
# Local render via the quarto-ci image (docker). Publishing is disabled (quartopub sunset).
#   ./render.sh -q   render 1-page + full resume, open both PDFs in Windows
#   ./render.sh      full site render + preview on :8080
set -e

IMG=ghcr.io/cameronrutherford/quarto-ci
PDF=docs/resume/onepager_resume.pdf
FULL=docs/resume/full_resume.pdf

case $1 in
-q) CMD="quarto render --profile onepager" ;;
*) CMD="quarto render && quarto preview --port 8080 --host 0.0.0.0 --no-browser" ;;
esac

docker image inspect $IMG >/dev/null 2>&1 || docker pull $IMG

docker run --rm $([ -t 0 ] && echo -it) -u "$(id -u):$(id -g)" -e HOME=/tmp -p 8080:8080 \
  -v "$PWD:/home/app" -w /home/app --entrypoint bash $IMG \
  -c "export PATH=/usr/local/texlive/latest/bin/x86_64-linux:/quarto/bin:\$PATH; $CMD"

if [ "$1" = "-q" ]; then
  for f in $PDF $FULL; do cmd.exe /C start "" "$(wslpath -w "$(realpath $f)")" 2>/dev/null; done
fi
exit 0
