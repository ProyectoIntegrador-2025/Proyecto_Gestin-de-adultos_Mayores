# INSTRUCCIONES DE DEBUG - PASO A PASO

## 🎯 **OBJETIVO**
Probar los endpoints de debug para identificar exactamente dónde está el problema.

## 📋 **PASOS A SEGUIR**

### 1. **REINICIAR EL BACKEND**
```bash
cd backend
npm start
```

### 2. **PROBAR ENDPOINTS EN ESTE ORDEN**

#### A) **Probar Controlador Básico**
**URL:** `http://localhost:5001/test`

**Resultado Esperado:**
```json
{"success": true, "message": "Controlador funciona", "timestamp": "..."}
```

#### B) **Probar Conexión de Base de Datos**
**URL:** `http://localhost:5001/test-db`

**Resultado Esperado:**
```json
{"success": true, "message": "Base de datos funciona", "result": [{"test": 1}]}
```

#### C) **Probar Respuesta Hardcoded**
**URL:** `http://localhost:5001/test-simple/AM003`

**Resultado Esperado:**
```json
{
  "data": [
    {
      "id_contacto": 1,
      "id_adulto_mayor": "AM003",
      "nombre_completo": "Test Contact",
      "parentesco": "Hijo",
      "telefono1": "123456789",
      "telefono2": "",
      "correo": "test@test.com",
      "es_emergencia": 0
    }
  ],
  "total": 1
}
```

#### D) **Probar Endpoint Real Sin Autenticación**
**URL:** `http://localhost:5001/debug/adultos/AM003/contactos`

**Este debería mostrar logs detallados en la consola del servidor.**

## 🔍 **QUÉ BUSCAR**

### Si **A) Falla**:
- ❌ Problema con el servidor Node.js
- ❌ Error en el archivo del controlador

### Si **B) Falla**:
- ❌ Problema de conexión a SQL Server
- ❌ Base de datos no existe o no está corriendo
- ❌ Credenciales incorrectas

### Si **C) Falla**:
- ❌ Problema en el routing o el controlador simple

### Si **D) Falla**:
- ❌ Problema en la query SQL específica
- ❌ Estructura de tabla incorrecta
- ❌ Los logs en consola mostrarán el error exacto

## 📊 **INSTRUCCIONES**

1. **Reinicia el backend**
2. **Prueba cada URL en el navegador en orden**
3. **Para cada una que falle, comparte:**
   - La respuesta que ves en el navegador
   - Los logs que aparecen en la consola del servidor
4. **Para la URL D), es crucial ver los logs de la consola**

## 🎯 **ESTO ME DIRÁ EXACTAMENTE:**
- Si es problema de conexión BD
- Si es problema de estructura de tabla  
- Si es problema de autenticación
- Si es problema en la query SQL

**Ejecuta estos pasos y comparte los resultados. Con esto podré darte la solución exacta.**