# Guía de Solución de Problemas - Conquista Salud

## Problemas Comunes y Soluciones

### 0. Error "Unable to resolve asset" (SOLUCIONADO ✅)

Este error ya fue corregido en `app.json`. Si aún lo ves:

**Solución**:
```bash
cd app
rm -rf node_modules
rm package-lock.json
npm install
npx expo start --clear
```

El problema era que Expo buscaba archivos de assets (icon.png, splash.png) que no existen. Se simplificó `app.json` para remover esas referencias innecesarias para el MVP.

### 1. Error con @rnmapbox/maps

Si obtienes errores relacionados con `@rnmapbox/maps`, prueba lo siguiente:

**Opción A: Reinstalar las dependencias**
```bash
cd app
rm -rf node_modules
rm package-lock.json
npm install
```

**Opción B: Usar react-native-maps en su lugar (más simple)**

Para la Fase MVP, podemos usar `react-native-maps` que es más estable:

1. Modifica `App.tsx` para usar `react-native-maps` en lugar de `@rnmapbox/maps`
2. Simplifica la configuración

### 2. Error de permisos de ubicación

**Android:**
Verifica que `app.json` incluya:
```json
"android": {
  "permissions": [
    "ACCESS_FINE_LOCATION",
    "ACCESS_COARSE_LOCATION"
  ]
}
```

**iOS:**
Verifica que `app.json` incluya los permisos en `infoPlist`.

### 3. Error con Expo Go

Si no funciona en Expo Go, algunas dependencias requieren un build nativo:

```bash
cd app
npx expo prebuild
npx expo run:android
# o
npx expo run:ios
```

### 4. Error "Cannot find module"

Limpia caché de Metro:
```bash
cd app
npx expo start --clear
```

### 5. TypeScript errors

Si ves muchos errores de TypeScript, ejecuta:
```bash
cd app
npm install --save-dev @types/react @types/react-native
```

## Alternativa Simplificada (Sin MapLibre)

Si MapLibre sigue dando problemas, aquí está una versión simplificada usando solo react-native-maps:

Ver: `App.simple.tsx` (archivo alternativo a crear si es necesario)

## Contacto

Si los problemas persisten, revisa:
1. Versión de Node.js: `node --version` (recomendado: v18 o v20)
2. Versión de npm: `npm --version` (recomendado: v9+)
3. Expo CLI instalado globalmente: `npm install -g expo-cli`
