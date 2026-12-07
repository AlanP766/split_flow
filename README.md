# split_flow

SplitFlow

Divide. Organiza. Disfruta.

SplitFlow es una aplicación móvil para dividir gastos entre grupos de personas: viajes, fiestas, equipos, casas compartidas, etc. Cada grupo registra quién pagó cada gasto, cómo se reparte entre los integrantes y calcula automáticamente cuánto debe cada quien y a quién.

Proyecto académico de la asignatura Desarrollo de Aplicaciones Móviles, Universidad Tecnológica del Norte de Guanajuato.

## Autor(es): Alan Palomino Mares, Daniel Delgado Torres
## Docente: Anastacio Rodriguez Garcia
## Plataforma objetivo: Android 7.0 (API 24) o superior. También corre en web.
## Versión actual: [1.0.0+1]

## Funciones
Registro e inicio de sesión con correo y contraseña o con Google.
Crear grupos y editarlos después.
Invitar integrantes por correo: la persona recibe la invitación y la acepta o rechaza.
Registrar gastos con división en partes iguales, por cantidad o por porcentaje.
Balance del grupo, deudas entre integrantes y registro de pagos totales o parciales.
Estadísticas por categoría y por mes.
Solicitud de salida de un grupo, que aprueba o rechaza el organizador.
Reportes de usuarios (los envía el organizador) que atiende el administrador, con opción de bloquear y desbloquear cuentas.
Notificaciones al celular de invitaciones, gastos nuevos y pagos, que cada persona puede activar o desactivar en Configuración.
Tema claro y oscuro.

## Roles
☆Miembro	Ver sus grupos, registrar gastos y pagos, aceptar invitaciones, pedir salir de un grupo.
☆Organizador	Lo anterior, más crear y editar grupos, invitar y quitar integrantes, editar o eliminar gastos, aprobar salidas y reportar usuarios.
☆Administrador	Gestionar usuarios (rol, bloqueo, eliminación), atender reportes y ver todos los grupos.

El rol Administrador no se elige al registrarse: se asigna cambiando el campo role a admin en el documento del usuario en Firestore.

## Privacidad

La app guarda en Firebase el nombre, correo, grupos a los que pertenece cada persona, y los gastos y pagos que se registran. Los datos se usan únicamente para que la aplicación funcione. Los demás integrantes de un grupo pueden ver el nombre de sus compañeros y los gastos del grupo. Cada persona puede apagar los avisos al celular en Configuración.

Para solicitar la eliminación de datos: 1225100350.apm@gmail.com

## Limitaciones
Requiere conexión a internet.
Los avisos al celular dependen de que el servicio notifier esté corriendo.
Los montos se manejan en una sola moneda.
Se distribuye como APK directo y android mostrará el aviso de instalación de orígenes desconocidos.

## Como instalar nuestra aplicacion
1. Primero meterse al link de la app:
https://alanp766.itch.io/splitflow
2. Descargar la app y aceptar en tu celular que puedan descargar  archivos de origen desconocido
3. Instalar la App
4. Usar la aplicacion cuando esta instalada (necesitas conexion a internet para usarla)