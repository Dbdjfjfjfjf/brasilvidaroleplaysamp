#!/usr/bin/env bash
# =====================================================================
# Setup do GitHub Codespaces para o repo News RP SA-MP (Medusa)
# Versoes alinhadas com:
#   app/build.gradle        -> compileSdk 33, targetSdk 28, minSdk 21, armeabi-v7a
#   prdownloader/build.gradle-> compileSdk 35
#   build.gradle raiz       -> AGP 8.4.0  (exige JDK 17)
#   gradle-wrapper          -> Gradle 8.6
# NDK NAO e usado pelo Gradle (externalNativeBuild esta comentado).
    # Para recompilar a lib nativa, rode com: INSTALL_NDK=1 bash .devcontainer/setup-android.sh
# =====================================================================
set -euo pipefail

ANDROID_HOME=/opt/android-sdk
export ANDROID_HOME ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

mkdir -p "$ANDROID_HOME/cmdline-tools"

# 1. Command line tools (sdkmanager)
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  cd /tmp
  curl -sSL -o cmdtools.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -q cmdtools.zip
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
fi

# 2. Licencas
yes | sdkmanager --licenses >/dev/null 2>&1 || true

# 3. SDK exigido pelos modulos
sdkmanager \
  "platform-tools" \
  "platforms;android-33" \
  "platforms;android-35" \
  "build-tools;34.0.0"

# 4. NDK opcional (so para recompilar jni/ com ndk-build)
if [ "${INSTALL_NDK:-0}" = "1" ]; then
  sdkmanager "ndk;26.2.11394342"
fi

# 5. local.properties (ja ignorado pelo .gitignore do repo)
cat > local.properties <<EOF
sdk.dir=/opt/android-sdk
EOF

# 6. Exportar variaveis em terminais novos
cat >> /etc/bash.bashrc <<'EOF'
export ANDROID_HOME=/opt/android-sdk
export ANDROID_SDK_ROOT=/opt/android-sdk
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
EOF

echo "=============================================="
echo "✅ SDK configurado em $ANDROID_HOME"
echo "   Compilar: ./gradlew :app:assembleDebug --no-daemon"
echo "=============================================="
