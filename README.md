# contratos_mobile_prueba1
## 📋 Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:
* **Windows 10/11** (64-bit).
* **Git**: [Descargar Git](https://git-scm.com/download/win).
* **PowerShell** 5.0 o posterior (viene instalado por defecto en Windows 10/11).

---

## 🛠️ Guía de Instalación del Entorno (Paso a Paso)

Sigue estos pasos si estás configurando una máquina nueva.

### 1. Instalar Flutter SDK

1.  Ve al sitio oficial y descarga la última versión estable: [Flutter SDK para Windows](https://docs.flutter.dev/get-started/install/windows).
2.  Descomprime el archivo zip y coloca la carpeta `flutter` en una ruta sencilla, por ejemplo: `C:\src\flutter` (No lo instales en `Archivos de Programa` por temas de permisos).
3.  **Actualizar el PATH de Windows**:
    * En la barra de búsqueda de Windows escribe: "Editar las variables de entorno del sistema".
    * Haz clic en "Variables de entorno".
    * En "Variables de usuario", selecciona la variable **Path** y dale a "Editar".
    * Agrega la ruta a la carpeta bin: `C:\src\flutter\bin`.
    * Reinicia tu consola (PowerShell o CMD).

Verifica la instalación ejecutando:
```bash
flutter --version

### 2. Configurar Android Studio y Herramientas

Descarga e instala Android Studio.

Abre Android Studio y ve a More Actions > SDK Manager.

En la pestaña SDK Platforms, asegúrate de descargar la última versión de Android (ej. Android 13 o 14).

En la pestaña SDK Tools, marca e instala las siguientes casillas:

    [x] Android SDK Build-Tools

    [x] Android SDK Command-line Tools (latest) (Muy importante)

    [x] Android Emulator

    [x] Android SDK Platform-Tools

Acepta las licencias de Android ejecutando este comando en tu terminal (y presiona 'y' a todo):

    flutter doctor --android-licenses

3. Configurar Visual Studio Code
    Instala VS Code.

    Abre VS Code y ve a la pestaña de Extensiones (Ctrl+Shift+X).

    Busca e instala las siguientes extensiones obligatorias:

    Flutter (Esto instalará automáticamente Dart).

(Opcional recomendado) Instala:

    Awesome Flutter Snippets.

    Error Lens (Para ver errores en línea).

4. Verificar el Estado General
Ejecuta el siguiente comando para asegurarte de que todo está en verde:

    flutter doctor

🚀 Configuración del Proyecto
Una vez que tienes el entorno listo, sigue estos pasos para levantar este proyecto:

1. Clonar el Repositorio

    git clone <URL_DEL_REPOSITORIO>
    cd <NOMBRE_DE_LA_CARPETA>

2. Instalar Dependencias
Descarga todas las librerías listadas en el pubspec.yaml:

    flutter pub get

3. Generar Archivos (Si aplica)
Si el proyecto usa generación de código (como build_runner, json_serializable, riverpod, etc.), ejecuta:

    dart run build_runner build --delete-conflicting-outputs

▶️ Ejecutar la Aplicación
Abre un emulador desde Android Studio o conecta tu dispositivo físico (activa la Depuración USB en tu celular).

En VS Code, selecciona el dispositivo en la barra inferior derecha.

Presiona F5 o ejecuta:

    flutter run

🧹 Comandos de Mantenimiento
Si tienes errores extraños de caché o compilación, usa estos comandos en orden:

Limpiar el proyecto (Borra la carpeta /build):

    flutter clean

Reinstalar dependencias:

    flutter pub get

Actualizar paquetes (Cuidado, esto cambia versiones):

    flutter pub upgrade
    
🆘 Solución de Problemas Comunes
Error: "JAVA_HOME is not set": Necesitas instalar el JDK (versión 17 es la recomendada actualmente para Flutter).

Error en CocoaPods (Solo Mac): Si te pasas a Mac, necesitarás ejecutar cd ios && pod install.

Dispositivo no encontrado: Asegúrate de que tu emulador esté encendido o tu cable USB funcione correctamente.