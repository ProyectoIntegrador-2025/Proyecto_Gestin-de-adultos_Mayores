# PASOS DE DEPURACIÓN PARA ERROR 500

He agregado logs detallados y herramientas de depuración para identificar exactamente dónde está fallando.

## 🛠️ Cambios Realizados

### 1. **Logs Detallados en el Controlador**
- ✅ Logs al inicio de `getContactosByAdulto`
- ✅ Logs de parámetros recibidos
- ✅ Logs de validación
- ✅ Logs antes y después de cada query SQL
- ✅ Logs de error detallados con stack trace

### 2. **Endpoint de Prueba Simple**
- ✅ `/test` endpoint sin autenticación
- ✅ Solo verifica que el controlador responde

### 3. **Script de Prueba de Base de Datos**
- ✅ `test_debug.js` para probar conexión BD
- ✅ Verifica estructura de tabla `contacto`
- ✅ Prueba queries similares al controlador

## 📋 Pasos para Debuggear

### Paso 1: Ejecutar Script de Prueba BD
```bash
cd C:\Users\etzio\Desktop\proyectocompleto (2)\proyectocompleto
node test_debug.js
```

**Esto te dirá:**
- ✅ Si la conexión a BD funciona
- ✅ Si la tabla `contacto` existe y tiene la estructura correcta
- ✅ Si hay datos para AM003
- ✅ Si la query del controlador funciona

### Paso 2: Probar Endpoint Simple
Abrir en navegador: `http://localhost:5001/test`

**Debería devolver:**
```json
{"success": true, "message": "Controlador funciona", "timestamp": "..."}
```

### Paso 3: Reiniciar Backend y Revisar Logs
```bash
cd backend
npm start
```

**Cuando hagas la petición a `/adultos/AM003/contactos`, verás en consola:**
- 🔍 Logs de inicio de función
- 🔍 Parámetros recibidos
- 🔍 Queries ejecutadas
- ❌ Error exacto si algo falla

### Paso 4: Probar Endpoint con Auth
En navegador del frontend, ir a `/adultos-mayores/AM003` y clic en "Contactos Familiares"

## 🎯 Qué Esperar

### Si el Script de BD Falla:
- ❌ Problema de conexión a base de datos
- ❌ Tabla `contacto` no existe
- ❌ Estructura de tabla incorrecta

### Si el Endpoint `/test` Falla:
- ❌ Problema en el servidor Node.js
- ❌ Error en el código del controlador

### Si los Logs Muestran Error en Query:
- ❌ Error de SQL syntax
- ❌ Columnas inexistentes
- ❌ Parámetros mal formados

## 🔧 Próximos Pasos Basados en Resultados

**Ejecuta el script `test_debug.js` primero y comparte el resultado.**

Basado en lo que muestre, sabré exactamente qué está fallando y cómo solucionarlo.