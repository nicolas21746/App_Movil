Levantamiento de la app paso a paso 

**Asegurate de tener esto antes de empezar a levantar la app:

1.Git instalado para poder clonar el repositorio.
2.Tener el editor de Visual Studio Code.
3.Proceder a instalar las extenciones desde el VS Code la de Flutter y la de Dart.


---------------INSTALACIONES------------------------

**--------Instalación de Android Studio
Android Studio para gestionar los simuladores y las licencias de Android.

1.Descarga e instala Android Studio.
2.Durante la instalación, asegúrate de incluir Android SDK, Android SDK Command-line Tools y Android Virtual Device.
3.Aceptar Licencias: Ejecuta el siguiente comando en la terminal para aceptar los términos legales:

Terminal
flutter doctor --android-licenses (Presiona y en cada opción que aparezca).
4.Desde Android Studio instala el emulador de tu preferencia con la version de androi.

**------Instalacion de Flutter
Si no tienes flutter instalado sigue las siguientes instruciones 
1-En tu navegador de preferencia busca la pagina oficial de Flutter e instala los SDK
2-Descomprime el archivo en una ruta de preferencia (C: \src\flutter)
3-Ingresa a configuracion y busca las variables de entorno del sistema y agrugra la dirrecion de la carpeta de bin (el archivo anterior) en los path.
4-Luego para verificar en la terminal de visual ejecuta el comando (flutter doctor) y asegurate que no salga ningun error critico 

-----------------------------------------------------

-----------------CONFIGURACION DEL PROYECTO-----------------

**Clonar el repositorio
Para clonar el repositorio abre la terminal de visual studio code y escribre esto:
git clone https://github.com/usuario/tu-repositorio.git
cd nombre-del-proyecto


------------------Considerar esto al abrir el codigo de la app-------------------------
**Comando para instalar depencia 
En la terminal de visual ejecuta el siguiente comando para eliminar los errores que aparecen al recien abrir el proyecto y esto se debe a la falta de depencia (flutter pub get)

**Asegurate de cambiar las url 
Debido que esto se ejecuta de forma local ingresa a las siguientes carpetas y busca la parte donde se implementa url y cambialo por la de tu backen 
login.dart,registro.dart y en websocket_service.dart

--------------------------------------------------------------------------------

---------------------Ejecucion de la app-------------------------------------
**Ejecucion de la App
Antes de correr la app seleciona el emulador de tu preferencia mediante estas dos opciones:

Opcion 1
1.Presiona la tecla (ctrl + shift + p) esto te abre la paleta de comandos 
2.escribe (Flutter: select Device) y elige tu emulador de preferencia
3.Presiona F5 o en la terminal de visual escribre (flutter run) para ejecutar la app
Opcion 2
1.Abre tu android studio y ejecuta el emulador instalado
2. ingresa a visual y ejecuta la app mediante f5 o desde la terminal con (flutter run)