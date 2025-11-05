#!/bin/bash

# IA Color Picker - Script de instalación para macOS
# ================================================

echo "🎨 IA Color Picker para macOS"
echo "=============================="
echo ""

# Función para mostrar mensaje con estilo
show_message() {
    echo "🔸 $1"
}

show_success() {
    echo "✅ $1"
}

show_error() {
    echo "❌ $1"
}

show_info() {
    echo "ℹ️  $1"
}

# Verificar si estamos en macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    show_error "Este script está diseñado para macOS únicamente"
    exit 1
fi

show_success "Sistema macOS detectado"

# Verificar si Flutter está instalado
if ! command -v flutter &> /dev/null; then
    show_error "Flutter no está instalado"
    show_info "Instalando Flutter automáticamente..."
    
    # Instalar Flutter usando Homebrew si está disponible
    if command -v brew &> /dev/null; then
        show_message "Instalando Flutter con Homebrew..."
        brew install --cask flutter
    else
        show_error "Homebrew no está instalado"
        show_info "Por favor instala Flutter manualmente desde: https://flutter.dev/docs/get-started/install/macos"
        exit 1
    fi
fi

show_success "Flutter está disponible"

# Verificar Xcode
if ! command -v xcodebuild &> /dev/null; then
    show_error "Xcode no está instalado"
    show_info "Por favor instala Xcode desde la App Store"
    exit 1
fi

show_success "Xcode está instalado"

# Aceptar licencias de Xcode si es necesario
show_message "Verificando licencias de Xcode..."
sudo xcodebuild -license accept 2>/dev/null || true

# Configurar directorio de trabajo
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

show_message "Trabajando en: $PROJECT_DIR"

# Limpiar proyecto anterior
show_message "Limpiando compilaciones anteriores..."
flutter clean

# Instalar dependencias
show_message "Instalando dependencias de Flutter..."
flutter pub get

# Habilitar soporte para macOS
show_message "Habilitando soporte para macOS..."
flutter config --enable-macos-desktop

# Verificar estado del sistema
show_message "Verificando configuración de Flutter..."
flutter doctor

# Función para compilar
build_app() {
    show_message "Compilando aplicación para macOS..."
    if flutter build macos --release; then
        show_success "Compilación exitosa!"
        
        APP_PATH="$PROJECT_DIR/build/macos/Build/Products/Release/IA Color Picker.app"
        if [ -d "$APP_PATH" ]; then
            show_success "Aplicación generada en: $APP_PATH"
            
            # Preguntar si copiar a Applications
            read -p "¿Quieres copiar la aplicación a /Applications? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                show_message "Copiando a /Applications..."
                cp -R "$APP_PATH" /Applications/
                show_success "Aplicación instalada en /Applications"
                show_info "Puedes encontrar 'IA Color Picker' en tu carpeta de Aplicaciones"
            fi
            
            # Preguntar si abrir la aplicación
            read -p "¿Quieres abrir la aplicación ahora? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                show_message "Abriendo IA Color Picker..."
                open "$APP_PATH"
            fi
        else
            show_error "No se pudo encontrar la aplicación compilada"
        fi
    else
        show_error "Error durante la compilación"
        return 1
    fi
}

# Función para ejecutar en modo desarrollo
run_dev() {
    show_message "Ejecutando en modo desarrollo..."
    flutter run -d macos
}

# Menú principal
echo ""
echo "¿Qué quieres hacer?"
echo "1) Compilar aplicación para distribución"
echo "2) Ejecutar en modo desarrollo"
echo "3) Solo verificar configuración"
echo ""
read -p "Selecciona una opción (1-3): " -n 1 -r
echo ""

case $REPLY in
    1)
        build_app
        ;;
    2)
        run_dev
        ;;
    3)
        show_success "Configuración verificada - Todo listo!"
        ;;
    *)
        show_error "Opción no válida"
        exit 1
        ;;
esac

echo ""
show_success "¡Proceso completado!"
echo ""
show_info "Características de la aplicación:"
echo "   🎨 Generador de colores aleatorios"
echo "   ⏸️ Función de pausa"
echo "   📋 Copia valores HEX y RGB"
echo "   📚 Historial de colores"
echo "   🖥️ Interfaz nativa para macOS"
echo "   ✨ Feedback háptico"
echo ""
show_info "Para reportar problemas: https://github.com/falconsoft3d/iacolorpicker"