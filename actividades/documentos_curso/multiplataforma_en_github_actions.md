# Configuración de GitHub Actions Multiplataforma en un Solo Archivo `.yml`

Para no llenar mi repositorio con múltiples carpetas nativas (`android/`, `ios/`, `macos/`, `linux/`, `windows/`) ni dividir el flujo en varios archivos, todo el proceso se centraliza en **un único archivo** (`.github/workflows/multiplataforma.yml`). 

Dentro de ese mismo archivo, cada plataforma corre como un `job` independiente y ejecuta `flutter create . --platforms=...` al vuelo en la nube para generar los archivos nativos solo durante la compilación, usando las siguientes acciones y librerías:

## 1. Acciones de GitHub (Para todas las plataformas)

* **`actions/checkout@v4`**: Descarga el código fuente del repositorio en la máquina virtual.
* **`subosito/flutter-action@v2`**: Instala el SDK de Flutter (`stable`) y Dart.
* **`actions/upload-artifact@v4`**: Guarda y publica los compilados finales de cada sistema operativo en la pestaña *Artifacts*.

## 2. Librerías y Entornos por Plataforma (dentro del mismo `.yml`)

### Android (`runs-on: ubuntu-latest`)
* **`actions/setup-java@v4` (Java 17 - Temurin)**: Necesario para que Gradle construya el paquete `.apk` o `.aab`.
* **Android SDK y Gradle**: Incluidos por defecto en la imagen de Ubuntu de GitHub.

### Escritorio Windows (`runs-on: windows-latest`)
* **Visual Studio Build Tools (C++)** y **CMake**: Librerías nativas necesarias para compilar el ejecutable `.exe` de escritorio (preinstaladas en `windows-latest`).

### Escritorio Linux (`runs-on: ubuntu-latest`)
Como Ubuntu en la nube no incluye entorno gráfico, se instalan estas librerías del sistema con `apt-get` dentro del paso de Linux:
* **`clang`**, **`cmake`** y **`ninja-build`**: Compiladores y herramientas de construcción en C++.
* **`pkg-config`**: Localizador de dependencias del sistema.
* **`libgtk-3-dev`**: Librería gráfica GTK3 para renderizar la ventana en Linux.
* **`liblzma-dev`**: Librería de compresión requerida por el motor de Flutter.

### Ecosistema Apple: macOS e iOS / App Store (`runs-on: macos-latest`)
* **Xcode** y **Command Line Tools**: Herramientas obligatorias de Apple para compilar tanto la app de escritorio en **macOS** (`.app`) como la de **iOS** (`.ipa`) en un mismo servidor macOS.
* **CocoaPods**: Gestor de dependencias nativas para enlazar paquetes en macOS e iOS.
* **Certificados `.p12` y perfiles `.mobileprovision`** (en *GitHub Secrets*): Requeridos únicamente si se firma el paquete para publicación oficial en App Store / Mac App Store.