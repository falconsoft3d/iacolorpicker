#!/bin/bash

echo "🎨 IA Color Picker - Instalación y Configuración"
echo "================================================="

# Verificar si Flutter está instalado
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter no está instalado."
    echo "📥 Descarga Flutter desde: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter encontrado"

# Mostrar información del sistema
echo "📊 Información del sistema:"
flutter --version

echo ""
echo "🔧 Configurando proyecto..."

# Limpiar proyecto
echo "🧹 Limpiando archivos anteriores..."
flutter clean

# Instalar dependencias
echo "📦 Instalando dependencias..."
flutter pub get

# Habilitar plataformas desktop
echo "🖥️ Habilitando soporte para desktop..."
flutter config --enable-macos-desktop
flutter config --enable-windows-desktop

# Verificar el estado del sistema
echo "🩺 Verificando estado del sistema..."
flutter doctor

echo ""
echo "✅ ¡Configuración completada!"
echo ""
echo "🚀 Comandos disponibles:"
echo "   Ejecutar en macOS:    flutter run -d macos"
echo "   Ejecutar en Windows:  flutter run -d windows"
echo "   Compilar para macOS:  flutter build macos --release"
echo "   Compilar para Windows: flutter build windows --release"
echo ""
echo "📱 Características de la aplicación:"
echo "   ✨ Generador de colores aleatorios"
echo "   🎨 Visualización en tiempo real"
echo "   ⏸️ Función de pausa"
echo "   📋 Copia en formatos HEX y RGB"
echo "   📚 Historial de colores"
echo "   🖥️ Interfaz nativa para desktop"
echo ""
echo "🎯 Para ejecutar la aplicación ahora, ejecuta:"
echo "   flutter run -d macos"