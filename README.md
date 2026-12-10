# TaskFlow

TaskFlow es una aplicación móvil para consultar y organizar tareas de tecnología y electrónica. Permite listar actividades, consultar su detalle, crear registros, editar títulos, cambiar su estado, eliminar tareas, buscar y filtrar resultados, además de configurar la apariencia.

**Problema:** los usuarios necesitan organizar actividades técnicas y académicas y reconocer rápidamente cuáles siguen pendientes.

**Usuario objetivo:** estudiantes que planifican y consultan sus actividades académicas.

## Requisitos

- Flutter SDK compatible con el SDK definido en `pubspec.yaml`.
- Dart SDK incluido con Flutter.
- Android SDK para ejecutar en Android.
- Un emulador o teléfono físico con el modo de desarrollador habilitado.
- Conexión a Internet para consultar JSONPlaceholder.

## Instalación

Desde la raíz del proyecto:

```shell
flutter pub get
flutter run
```

## Arquitectura

TaskFlow sigue el flujo:

`View → ViewModel → Repository → TaskApiService → API`

- Las pantallas se encuentran en `lib/features/tasks/presentation/`.
- `TasksViewModel` conserva el estado de la interfaz y aplica búsqueda y filtrado.
- `TaskRepository` define la abstracción de acceso a datos.
- `RemoteTaskRepository` coordina las respuestas de la API y los títulos editados guardados localmente.
- `TaskApiService` realiza las solicitudes HTTP con Dio.
- `Task` representa la entidad usada por la aplicación y se transforma desde el JSON recibido.
- Las preferencias de tema y navegación están en `lib/core/` y `lib/app/`.

## Alcance de TaskFlow

**Problema:** organizar actividades de tecnología y electrónica y reconocer cuáles siguen pendientes.  
**Usuario objetivo:** estudiante que planifica y consulta sus actividades académicas.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero definir los datos de cada registro para guardar la información necesaria.
   - Criterio: cada tarea de ejemplo tiene identificador, título, descripción, prioridad, estado y usuario.
2. Como estudiante, quiero consultar una pantalla de bitácora para ver mis registros.
   - Criterio: la pantalla inicial muestra las cinco tareas en una lista desplazable.
3. Como estudiante, quiero identificar rápidamente cada registro para distinguir su contenido y estado.
   - Criterio: cada tarjeta muestra el título y la prioridad, e indica visualmente si está completada.
4. Como estudiante, quiero abrir un registro para consultar sus datos completos.
   - Criterio: al seleccionar una tarjeta se muestra su descripción, prioridad, estado e identificador de usuario.
5. Como estudiante, quiero filtrar la bitácora por categoría para encontrar registros de un tipo específico.
   - Criterio: al elegir una categoría, la lista muestra solo los registros que pertenecen a ella. Esta función requiere incorporar el campo de categoría al modelo; todavía no está implementada.

### Tareas de este proyecto

1. **Definir los datos de cada registro:** establecer qué información se guardará: título, descripción, categoría, fecha y estado.
2. **Diseñar la pantalla de la bitácora:** crear una interfaz clara para consultar registros de tecnología y electrónica.
3. **Crear la tarjeta de registro:** mostrar el título, la descripción, la categoría y el estado en cada elemento.
4. **Implementar la lista de registros:** mostrar las entradas de la bitácora en una lista desplazable.
5. **Agregar filtros por categoría:** filtrar la bitácora por tipo de registro.

### Modelo de datos actual

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | entero | Identificador único de la tarea |
| `title` | texto | Título de la actividad |
| `description` | texto | Descripción de la actividad |
| `priority` | texto | Prioridad: Alta, Media o Baja |
| `isCompleted` | booleano | Indica si la actividad está completada |
| `userId` | entero | Identificador del usuario de prueba |

El modelo actual aún no incluye categoría ni fecha.

### Pantallas previstas

- **Lista:** tarjetas con el título, prioridad y estado; permite abrir el detalle.
- **Detalle:** muestra la descripción, prioridad, estado e identificador del usuario.
- **Filtro por categoría:** pendiente de implementar junto con el campo de categoría.

### Requisitos no funcionales

- La navegación debe ser clara y comprensible.
- Un identificador inexistente debe mostrar un mensaje en lugar de cerrar la aplicación.
- La lista debe permitir consultar todas las tareas mediante desplazamiento.

### Contrato de API previsto

| Método y ruta | Propósito |
|---|---|
| `GET /tasks` | Listar tareas |
| `GET /tasks/:id` | Consultar el detalle de una tarea |
| `POST /tasks` | Crear una tarea |
| `PATCH /tasks/:id` | Actualizar una tarea |
| `DELETE /tasks/:id` | Eliminar una tarea |

La API es una propuesta para una etapa futura. Estas rutas aún no están conectadas a un servidor.

## API y limitaciones

TaskFlow consulta la API remota `https://jsonplaceholder.typicode.com/todos?userId=2` mediante `TaskApiService` y conserva el repositorio remoto en `main.dart`.

Los campos recibidos se asignan así:

| Campo de la API | Campo de `Task` |
|---|---|
| `id` | `id` |
| `title` | `title` |
| `completed` | `isCompleted` |
| `userId` | `userId` |

La API no incluye `description` ni `priority`, por lo que TaskFlow usa `Sin descripción (API)` y `Sin prioridad (API)` como valores por defecto.

Los endpoints utilizados son:

| Método y ruta | Propósito |
|---|---|
| `GET /todos?userId=2` | Consultar las tareas del usuario 2 |
| `POST /todos` | Intentar crear una tarea |
| `PATCH /todos/:id` | Intentar actualizar el título y el estado |
| `DELETE /todos/:id` | Intentar eliminar una tarea |

Los cambios locales de título se conservan en `SharedPreferences` mediante `TaskTitleOverridesStore`, por lo que vuelven a aparecer al reiniciar la aplicación.

Marcar una tarea como completada o pendiente modifica la copia en memoria y no debe interpretarse como persistencia en JSONPlaceholder.

> Nota: JSONPlaceholder simula las operaciones de escritura. Las solicitudes `POST`, `PATCH` y `DELETE` pueden responder con éxito, pero los cambios no se conservan permanentemente en el servidor.

## Estados de carga y evidencia

La pantalla de tareas escucha `TasksViewModel` con `context.watch` y usa `context.read` para iniciar cargas y reintentos. Mientras se consulta la API aparece un indicador de carga; cuando la respuesta contiene tareas, se muestra la lista remota. Una respuesta vacía muestra el estado vacío y una consulta fallida muestra un mensaje con la acción **Reintentar**. La lista ya cargada se conserva si falla una actualización.

Para reproducir y capturar cada estado:

1. **Lista / éxito:** ejecuta la aplicación con conexión a internet. La API remota devuelve las tareas del usuario 2; captura la lista una vez que termine la carga.
2. **Carga:** pulsa el botón de actualizar o desliza hacia abajo en la lista y captura el indicador mientras la solicitud está en curso. Como la solicitud puede terminar rápido, repítelo si hace falta.
3. **Vacío:** cambia temporalmente `TaskApiService.userId` de `2` a `999` en `lib/features/tasks/data/task_api_service.dart`, reinicia la aplicación y captura el mensaje de lista vacía. Después restaura el valor `2`.
4. **Error y recuperación:** sin conexión a internet, pulsa actualizar para mostrar el error y captura esa pantalla. Restablece la conexión y pulsa **Reintentar**; la lista remota debe volver a mostrarse sin reiniciar la aplicación. Captura también la lista recuperada.

## Búsqueda y filtrado

La lista conserva todas las tareas cargadas en `TasksViewModel` y calcula `visibleTasks`
para aplicar simultáneamente búsqueda por título y el filtro de tareas pendientes.
El campo mantiene su texto durante las reconstrucciones y **Limpiar filtros** restablece
ambas opciones. Cuando no hay coincidencias, la pantalla muestra un mensaje distinto del
estado vacío de la API.

## Pruebas

Desde la raíz del proyecto, ejecuta:

```shell
dart format lib test
flutter analyze
flutter test
```

La suite cubre el modelo de datos, el ViewModel, los widgets principales y la conservación local de títulos al recargar desde el repositorio remoto.

## Capturas

Incluye capturas de:

- Lista de tareas con datos cargados.
- Detalle de una tarea.
- Formulario de creación.
- Estado de carga o error con recuperación mediante **Reintentar**.
