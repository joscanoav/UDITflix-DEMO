# Seguridad

Reglas de seguridad que se aplican en todas las fases del proyecto.

- No incluir contraseñas ni tokens en el código.
- No subir archivos .env reales a GitHub.
- Usar variables de entorno.
- Usar usuarios MySQL con privilegios mínimos.
- Trabajar con datos ficticios.
- No publicar documentación privada ni información personal de estudiantes.
- La API se conecta con una cuenta exclusiva de privilegios mínimos (en A1, solo `SELECT` sobre `uditflix.contenidos`); nunca con `root` ni con la cuenta administradora.
- La cuenta administradora (`uditflix_admin`) solo sirve para administrar la base de datos y no se usa en la configuración de la aplicación.
- Los scripts SQL no contienen contraseñas: llevan marcadores que se sustituyen en una copia local que no se guarda.
- Las copias de la base de datos que se hagan durante el desarrollo se guardan fuera del repositorio.
