# RokuPeliculas

Aplicación Roku enfocada en películas y en un flujo modular de búsqueda, normalización y selección de fuentes.

## Estado actual

- Estructura inicial SceneGraph creada.
- Pantalla inicial como punto de entrada.
- Registro de proveedores separado de la interfaz.
- Normalizador común de resultados con campos de proveedor, calidad, idioma y formato.
- Sin proveedores reales configurados todavía: se requiere una API propia o un proveedor cuyo uso esté autorizado.
- La reproducción se integrará con el reproductor nativo de Roku cuando exista una fuente compatible y autorizada.

## Estructura

- `manifest`: configuración del canal Roku.
- `source/main.brs`: entrada de la aplicación.
- `components/HomeScene.xml`: interfaz inicial.
- `source/HomeScene.brs`: interacción de la pantalla.
- `source/ProviderRegistry.brs`: registro, consulta y normalización de proveedores.

## Desarrollo

El proyecto no contiene todavía el ZIP/código de la aplicación Roku anterior. Por eso esta base no afirma reproducir su diseño o navegación original. Se podrá integrar esa interfaz cuando se incorpore su código fuente.

No se deben guardar tokens, contraseñas, claves privadas ni URLs privadas en este repositorio público.
