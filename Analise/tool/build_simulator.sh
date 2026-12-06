#!/usr/bin/env bash
# Gera um .app para o iOS Simulator (arm64) a partir do mesmo codigo da IPA.
#
# Por que existe: a IPA (`flutter build ipa`) e build de aparelho e nao roda no
# simulador. Alem disso `google_mlkit_text_recognition` nao tem slice arm64 de
# simulador, entao o app completo nao compila para o simulador em Mac Apple Silicon.
#
# Como funciona: trabalha numa COPIA temporaria do projeto, remove o MLKit e troca
# o OCR por um stub. O codigo-fonte do repositorio nunca e alterado.
# Limitacao: no .app de simulador o OCR de PDF escaneado nao funciona (PDF com texto
# nativo funciona). Todo o resto e o mesmo codigo da IPA.
#
# Uso: ./tool/build_simulator.sh [build_number]
#   Sem argumento usa o build number do pubspec.yaml.
# Saida: build/ios/simulator/Caderno de Solo.app
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

VERSION_STRING="$(grep '^version: ' pubspec.yaml | awk '{print $2}')"
VERSION_NAME="${VERSION_STRING%%+*}"
BUILD_NUMBER="${1:-${VERSION_STRING##*+}}"

if ! [[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
  echo "[SIM] Build number invalido: $BUILD_NUMBER"
  exit 1
fi

OUT_DIR="$ROOT_DIR/build/ios/simulator"
OUT_APP="$OUT_DIR/Caderno de Solo.app"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/soloforte_sim.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

echo "[SIM] Copiando projeto para area temporaria..."
rsync -a \
  --exclude '/build' --exclude '/.dart_tool' --exclude '/ios/Pods' \
  --exclude '/ios/.symlinks' --exclude '/ios/build' --exclude '/.git' \
  "$ROOT_DIR/" "$WORK_DIR/Analise/"
cd "$WORK_DIR/Analise"

echo "[SIM] Removendo MLKit e stubando OCR (apenas na copia)..."
python3 - <<'PY'
import re, pathlib

pub = pathlib.Path('pubspec.yaml')
pub.write_text(re.sub(r'(?m)^\s*google_mlkit_text_recognition:.*\n', '', pub.read_text()))

p = pathlib.Path('lib/data/lab_templates/pdf_text_extractor.dart')
s = p.read_text()
s = s.replace(
    "import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';\n", '')
start = s.index('  Future<String> _extractWithOcr(Uint8List bytes) async {')
end = s.index('\n  }\n', start) + len('\n  }\n')
s = s[:start] + (
    "  Future<String> _extractWithOcr(Uint8List bytes) async => '';\n") + s[end:]
p.write_text(s)
PY

echo "[SIM] flutter pub get..."
flutter pub get >/dev/null

echo "[SIM] Preparando projeto iOS (pods e configuracao do Flutter)..."
flutter build ios --simulator --debug --config-only \
  --dart-define=ANALISE_MOCK_MODE=false \
  --build-name "$VERSION_NAME" \
  --build-number "$BUILD_NUMBER"

# `flutter build ios --simulator` falha aqui ("Flutter.framework does not contain
# architectures arm64 x86_64"). Com xcodebuild e ARCHS=arm64 explicito compila.
echo "[SIM] Compilando para simulador (arm64, debug) com xcodebuild..."
xcodebuild \
  -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -configuration Debug \
  -sdk iphonesimulator \
  -derivedDataPath "$WORK_DIR/dd" \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=YES EXCLUDED_ARCHS= \
  build

APP_SRC="$(find "$WORK_DIR/dd/Build/Products/Debug-iphonesimulator" -maxdepth 1 -name '*.app' | head -1)"
[[ -d "$APP_SRC" ]] || { echo "[SIM] .app nao encontrado"; exit 1; }

EXEC="$(plutil -extract CFBundleExecutable raw "$APP_SRC/Info.plist")"
ARCHS="$(lipo -archs "$APP_SRC/$EXEC")"
case "$ARCHS" in
  *arm64*) ;;
  *) echo "[SIM] Binario sem arm64 ($ARCHS): nao roda no simulador Apple Silicon"; exit 1 ;;
esac

mkdir -p "$OUT_DIR"
rm -rf "$OUT_APP"
cp -R "$APP_SRC" "$OUT_APP"

echo "[SIM] OK: $OUT_APP (build $VERSION_NAME+$BUILD_NUMBER, archs: $ARCHS)"
echo "[SIM] Instalar: xcrun simctl install booted \"$OUT_APP\" && xcrun simctl launch booted com.soloforte.soloforte"
