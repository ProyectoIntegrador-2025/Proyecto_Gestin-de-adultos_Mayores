# Script para limpiar comentarios decorados
$rutaBase = "c:\Users\etzio\Desktop\proyectocompleto (2)\proyectocompleto (2)\proyectocompleto"

# Archivos a procesar
$archivos = @(
    "$rutaBase\backend\db\security_setup.sql",
    "$rutaBase\backend\db\verify_security.sql",
    "$rutaBase\backend\app.js",
    "$rutaBase\backend\controllers\*.js",
    "$rutaBase\backend\routes\*.js",
    "$rutaBase\backend\middlewares\*.js",
    "$rutaBase\frontend\src\*.js",
    "$rutaBase\frontend\src\components\*.js",
    "$rutaBase\frontend\src\services\*.js"
)

foreach ($patron in $archivos) {
    $archivosEncontrados = Get-ChildItem $patron -ErrorAction SilentlyContinue
    foreach ($archivo in $archivosEncontrados) {
        Write-Host "Procesando: $($archivo.Name)"
        $contenido = Get-Content $archivo.FullName -Raw
        
        # Limpiar comentarios decorados
        $contenido = $contenido -replace '/\*\*+[^*]*\*+/', ''
        $contenido = $contenido -replace '//\s*[=#*-]{3,}.*', ''
        $contenido = $contenido -replace '--\s*[=#*-]{3,}.*', ''
        
        # Eliminar líneas vacías múltiples
        $contenido = $contenido -replace '\n\s*\n\s*\n', "`n`n"
        
        Set-Content $archivo.FullName $contenido -NoNewline
    }
}

Write-Host "Limpieza completada"
