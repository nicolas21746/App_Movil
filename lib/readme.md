Documentación Técnica del Proyecto de Chat
Este proyecto es una aplicación de mensajería que permite a los usuarios registrarse, entrar con su cuenta y chatear con otros en tiempo real.

¿Cómo funciona por dentro?
Entrada y Registro: La app se comunica con un servidor para revisar que tu usuario y contraseña sean correctos. Si todo está bien, la app guarda tu nombre para mostrarlo en el menú y en los mensajes que envíes.

El Chat en vivo: A diferencia de una página web normal, el chat usa una conexión "siempre abierta". Esto permite que los mensajes aparezcan al instante en cuanto alguien los envía, sin que tengas que refrescar la pantalla.

Fluidez visual: Hemos ajustado el código para que, al abrir el chat o usar el teclado, la pantalla no se trabe. La lista de mensajes se mueve sola hacia abajo para que siempre veas lo último que escribieron.

Partes principales de la App
Pantalla de Acceso: Donde validamos que los datos estén completos antes de intentar entrar.

Pantalla de Chat: El lugar donde ocurre la magia. Gestiona la llegada de nuevos mensajes y permite escribir de forma cómoda.

Menú Lateral: Un panel que sale de un lado para mostrar tu perfil (nombre y foto) y darte la opción de cerrar sesión de forma segura.

Diseño unificado: Todos los colores y formas de los botones se controlan desde un solo lugar. Así, si queremos cambiar el color de la app, lo hacemos en un segundo sin romper nada.

Datos para tener en cuenta
Para que la app funcione, el servidor debe estar encendido. Si el teléfono no tiene internet o el servidor falla, la app te avisará con un mensaje sencillo en lugar de cerrarse sola.