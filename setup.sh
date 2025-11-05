#!/bin/bash

echo "🎨 Configurando IA Color Picker..."

# Verificar si Flutter está instalado
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter no está instalado. Por favor instala Flutter desde https://flutter.dev"
    exit 1
fi

echo "✅ Flutter detectado"

# Verificar la versión de Flutter
flutter doctor

echo "📦 Instalando dependencias..."
flutter pub get

# Habilitar soporte para desktop
echo "🖥️ Habilitando soporte para desktop..."
flutter config --enable-macos-desktop
flutter config --enable-windows-desktop

echo "🔧 Creando configuraciones específicas de plataforma..."

# Verificar permisos en macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "🍎 Configurando para macOS..."
    echo "⚠️  La aplicación solicitará permisos de captura de pantalla al ejecutarse"
fi

# Para Windows
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
    echo "🪟 Configurando para Windows..."
fi

echo "✅ Configuración completada!"
echo ""
echo "Para ejecutar la aplicación:"
echo "  macOS:   flutter run -d macos"
echo "  Windows: flutter run -d windows"
echo ""
echo "Para compilar:"
echo "  macOS:   flutter build macos --release"
echo "  Windows: flutter build windows --release"