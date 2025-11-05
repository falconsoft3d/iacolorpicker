#!/usr/bin/env python3
"""
Script auxiliar para obtener la posición actual del mouse en macOS
"""

try:
    import Cocoa
    import sys
    
    # Obtener la posición del mouse
    mouse_location = Cocoa.NSEvent.mouseLocation()
    
    # En macOS, el sistema de coordenadas Y está invertido (0,0 está en la esquina inferior izquierda)
    # Necesitamos convertir a coordenadas de pantalla normales
    screen_frame = Cocoa.NSScreen.mainScreen().frame()
    screen_height = screen_frame.size.height
    
    # Convertir coordenadas
    x = mouse_location.x
    y = screen_height - mouse_location.y
    
    # Imprimir las coordenadas en formato "x,y"
    print(f"{x},{y}")
    
except ImportError:
    # Fallback si no está disponible Cocoa
    print("800,400")  # Coordenadas por defecto
except Exception as e:
    # En caso de cualquier error, usar coordenadas por defecto
    print("800,400")