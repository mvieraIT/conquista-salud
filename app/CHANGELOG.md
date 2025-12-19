# Cambios Realizados - Corrección de Dependencias

## Problema Original
MapLibre (`@rnmapbox/maps`) requiere configuración nativa compleja y no funciona bien con Expo Go en desarrollo.

## Solución Implementada

### 1. Reemplazo de MapLibre por react-native-maps
- **Antes**: Usábamos `@rnmapbox/maps` (MapLibre)
- **Ahora**: Usamos `react-native-maps` (nativo de React Native)
- **Ventaja**: Funciona perfectamente con Expo Go, sin necesidad de build nativo

### 2. Archivos Modificados

#### `app/App.tsx`
- Cambiado de `MapLibreGL` a `MapView` de `react-native-maps`
- Simplificado el código del mapa
- Usa `showsUserLocation` nativo para mostrar ubicación
- Compatible con Google Maps (Android) y Apple Maps (iOS)

#### `app/app.json`
- Eliminado el plugin de `@rnmapbox/maps`
- Mantenido solo el plugin de `expo-location`

#### `app/package.json`
- Las dependencias están correctas
- `react-native-maps@1.10.0` ya estaba instalado

### 3. Nuevos Archivos

#### `app/TROUBLESHOOTING.md`
- Guía de solución de problemas comunes
- Instrucciones para diferentes escenarios

## Cómo Probar

### Opción 1: Expo Go (Recomendado para desarrollo)

```bash
cd app
npx expo start
```

Luego escanea el código QR con la app Expo Go en tu teléfono.

**Nota**: En Expo Go los mapas se verán básicos. Para mapas completos, usa build nativo.

### Opción 2: Build Nativo (Para producción)

```bash
cd app
npx expo prebuild
npx expo run:android
# o
npx expo run:ios
```

## Funcionalidad Actual

✅ **Funciona**:
- Solicitud de permisos de ubicación
- Mapa interactivo (zoom, pan)
- Marcador en ubicación actual
- Visualización de coordenadas
- Compatible con Android e iOS

⏳ **Próximas Features** (Sprint 1):
- Dibujo de polígonos en el mapa
- Guardar zonas en Supabase
- Visualizar zonas de otros usuarios

## MapLibre fue removido

Si necesitas MapLibre en el futuro (para estilos personalizados de mapas), se puede agregar cuando hagas un build nativo. Para el MVP, `react-native-maps` es suficiente.

## Dependencias Actuales

Todas las versiones son compatibles con Expo 50:
- expo: 50.0.21
- react-native: 0.73.6
- react-native-maps: 1.10.0
- expo-location: 16.5.5
- @supabase/supabase-js: 2.89.0

## Verificación

Para verificar que todo está OK:

```bash
cd app
npm test  # Ejecuta tests unitarios
npx expo doctor  # Verifica configuración de Expo
```

## ¿Por qué este cambio es mejor para el MVP?

1. **Más simple**: Menos configuración
2. **Más estable**: No hay problemas de versiones nativas
3. **Más rápido**: Funciona inmediatamente en Expo Go
4. **Suficiente funcionalidad**: Para Sprint 0 solo necesitamos mostrar el mapa

---

**Estado**: ✅ Listo para usar  
**Siguiente paso**: Ejecutar `npx expo start` y probar en tu dispositivo
