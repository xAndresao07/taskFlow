# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** https://github.com/xAndresao07/taskFlow
- **APK release:** `build/app/outputs/flutter-apk/app-release.apk` (51.6 MB). Es un archivo generado localmente; adjúntalo o súbelo al medio de entrega indicado por el curso.
- **Problema que resuelve:** TaskFlow ayuda a estudiantes a organizar actividades técnicas y académicas y reconocer cuáles siguen pendientes. Permite consultar tareas, ver su detalle y realizar operaciones CRUD desde una sola aplicación.
- **Usuario objetivo:** estudiantes que planifican y consultan actividades académicas.
- **Historial:** al preparar esta presentación, la rama remota `main` muestra 15 commits, hasta `9ac4b06`.

## 2. Resultado de la aplicación

Las cuatro capturas PNG ya están guardadas en `docs/capturas/`. Abre la vista previa de Markdown para verlas aquí.

![Listado remoto de tareas](capturas/01-lista.png)

*Listado de tareas cargado desde la API.*

![Detalle de una tarea](capturas/02-detalle.png)

*Detalle de una tarea seleccionada.*

![Formulario y validación](capturas/03-formulario.png)

*Formulario de creación mostrando sus campos y validación.*

![Error recuperable y Reintentar](capturas/04-error-reintentar.png)

*Mensaje de error de conexión con la acción Reintentar visible.*

## 3. Cómo funciona

- **Arquitectura:** `View → ViewModel → Repository → TaskApiService → API`.
- **API:** `https://jsonplaceholder.typicode.com`.
- **Endpoints usados:**
  - `GET /todos?userId=2`: listar tareas.
  - `POST /todos`: solicitar la creación de una tarea.
  - `PATCH /todos/:id`: solicitar la actualización del título y el estado.
  - `DELETE /todos/:id`: solicitar la eliminación de una tarea.
- **Flujo comprobado:** el APK release se instaló en un teléfono Android 17 y cargó tareas remotas. `flutter test` cubre la validación del formulario y los estados de error y reintento.
- **Pruebas:** `flutter analyze` sin problemas y `flutter test` con todas las pruebas aprobadas.
- **Limitación conocida:** JSONPlaceholder simula las escrituras. `POST`, `PATCH` y `DELETE` pueden responder correctamente, pero sus cambios no se conservan en el servidor; al volver a cargar, `GET` devuelve los datos originales.

## Archivos de captura

- `capturas/01-lista.png`
- `capturas/02-detalle.png`
- `capturas/03-formulario.png`
- `capturas/04-error-reintentar.png`
