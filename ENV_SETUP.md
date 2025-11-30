# Configuración de Variables de Entorno (.env)

## Configuración Requerida

1. **Copia el archivo `.env.example`** a `.env`*(o abre tu archivo .env si ya tienes uno):
   ```bash
   cp .env.example .env
   ```

2. **Edita `.env`** y reemplaza los valores placeholder:
   ```
   GOOGLE_MAPS_API_KEY=tu_api_key_aqui
   ```

## Obtener la API Key de Google Maps

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Crea un nuevo proyecto
3. Habilita la API de Google Maps
4. Crea una credencial de clave API
5. Copia la clave y pégala en `.env`

## Importante ⚠️

- ✅ `.env.example` SÍ se sube a GitHub (sin valores reales)
- ❌ `.env` NO se sube a GitHub (contiene claves reales)
- El `.env` está en el archivo `.gitignore` para evitar subidas accidentales

## Desarrollo

Durante el desarrollo local, asegúrate de que tu `.env` tenga los valores correctos. La app cargará automáticamente estas variables en `main()`.
