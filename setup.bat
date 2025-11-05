@echo off
echo 🎨 Configurando IA Color Picker para Windows...

REM Verificar si Flutter está instalado
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Flutter no está instalado. Por favor instala Flutter desde https://flutter.dev
    pause
    exit /b 1
)

echo ✅ Flutter detectado

REM Verificar el estado del sistema
flutter doctor

echo 📦 Instalando dependencias...
flutter pub get

REM Habilitar soporte para desktop
echo 🖥️ Habilitando soporte para desktop...
flutter config --enable-windows-desktop

echo ✅ Configuración completada!
echo.
echo Para ejecutar la aplicación:
echo   flutter run -d windows
echo.
echo Para compilar:
echo   flutter build windows --release

pause