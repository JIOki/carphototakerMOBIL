# Blueprint: Auto Cámara Local

## Visión General

`Auto Cámara Local` es una aplicación para Flutter diseñada para capturar imágenes de forma automática a intervalos de tiempo definidos por el usuario. La aplicación permite a los usuarios tomar fotos sin intervención manual, guardarlas localmente en su dispositivo y gestionarlas a través de una galería integrada. Está diseñada para ser compatible tanto con plataformas móviles (Android) como con la web.

## Características y Diseño Implementados (Versión Actual)

### **Funcionalidad Principal:**

*   **Captura Automática:** Los usuarios pueden iniciar y detener la captura de fotos a intervalos regulares.
*   **Intervalo Ajustable:** Se puede configurar el tiempo entre cada foto, desde 1 segundo hasta 60 segundos, mediante un slider.
*   **Vista Previa de la Cámara:** Muestra en tiempo real lo que la cámara está viendo.
*   **Contador de Fotos:** Un contador visible muestra el número total de imágenes capturadas en la sesión actual.
*   **Galería de Miniaturas:** Las fotos tomadas se muestran en una cuadrícula (GridView) en la parte inferior de la pantalla, actualizándose al instante.
*   **Selección de Imagen Externa:** Un botón flotante permite al usuario seleccionar una imagen de la galería del dispositivo para visualizarla en el visor principal.

### **Gestión de Archivos:**

*   **Guardado Multiplataforma:** La aplicación utiliza un sistema de guardado condicional:
    *   **Móvil (Android/iOS):** Al presionar "Guardar Todo", se abre el selector de directorios del sistema para que el usuario elija dónde guardar las imágenes.
    *   **Web:** Al presionar "Guardar Todo", las imágenes se comprimen en un archivo `.zip` y se descargan automáticamente.
*   **Manejo de Permisos:** La aplicación solicita los permisos de cámara necesarios al iniciarse.

### **Diseño y UX:**

*   **Interfaz Clara:** La UI está organizada en tres secciones principales: el visor de la cámara, el panel de control y la galería de miniaturas.
*   **Controles Intuitivos:** Botones claros para "Iniciar/Detener" captura y "Guardar Todo", con iconos y colores que indican el estado actual (verde para iniciar, rojo para detener).
*   **Feedback al Usuario:** Se muestran mensajes (Snackbars) para notificar al usuario sobre acciones completadas (ej. "Imágenes guardadas") o errores (ej. "Permisos denegados").

---

## Plan de Implementación (Próximos Cambios)

### **Resumen de Nuevos Requisitos:**

1.  **Flujo de Usuario Modificado:** El usuario primero deberá seleccionar una carpeta de destino. La captura de imágenes comenzará después de esta selección, y cada foto se guardará automáticamente en la carpeta elegida. Si no se selecciona una carpeta, se utilizará una ruta por defecto.
2.  **Galería en Tiempo Real:** La galería de miniaturas se seguirá actualizando en tiempo real a medida que se guardan las fotos.
3.  **Pantalla Siempre Activa:** La pantalla del dispositivo se mantendrá encendida y sin bloquearse mientras la aplicación esté en uso activo (durante la captura).

### **Pasos Técnicos:**

1.  **Añadir Dependencias:**
    *   `wakelock`: Para evitar que la pantalla se suspenda.

2.  **Modificar la Interfaz de Usuario (UI):**
    *   Añadir un nuevo botón "Seleccionar Carpeta".
    *   El botón "Iniciar Captura" permanecerá deshabilitado hasta que se haya seleccionado una carpeta.
    *   Eliminar el botón "Guardar Todo", ya que el guardado será automático.

3.  **Implementar Lógica de Guardado Automático:**
    *   Se creará una variable para almacenar la ruta de la carpeta seleccionada.
    *   La función `_takePicture` será modificada para que, inmediatamente después de capturar una imagen, la guarde en la ruta especificada.
    *   Se adaptará el `SaveService` para manejar el guardado de una sola imagen a la vez.

4.  **Implementar "Pantalla Siempre Activa" (Wakelock):**
    *   Se habilitará `Wakelock` cuando el usuario inicie la captura.
    *   Se deshabilitará cuando la captura se detenga o la aplicación se cierre para restaurar el comportamiento normal del dispositivo.
