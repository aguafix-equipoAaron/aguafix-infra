# aguafix-infra

Infraestructura de AguaFix en AWS con Terraform: EC2 con Docker, security group,
key pair, bucket S3 de fotos y rol IAM. El user_data instala Docker, levanta la
API con Postgres y actualiza el dominio de No-IP.
## Arranque del servidor y No-IP

Terraform crea el bucket de fotos y asocia el perfil IAM a la EC2. El perfil permite subir objetos a `reports/` y `repairs/`. Las fotos de esas dos rutas tienen lectura pública. Usar un bucket nuevo y dedicado al proyecto: el destroy elimina su contenido.

En el primer arranque, Ubuntu espera el bloqueo de apt, instala Docker y Compose y genera `/opt/aguafix/.env` y `compose.yaml` con propietario `ubuntu`. Compose espera a PostgreSQL, ejecuta las migraciones y publica la API en el puerto 80. PostgreSQL conserva sus datos en un volumen local mientras exista la instancia.

En No-IP, asociar la DDNS Key únicamente al hostname del equipo. El servicio `aguafix-ddns` usa el alias de actualización `all.ddnskey.com` en el arranque inicial y en los siguientes. La URL del front usa el hostname real. El estado de Terraform y el user data contienen configuración sensible. Mantenerlos privados.

Tras el apply, desde la sesión SSH de I3:

```sh
sudo cloud-init status --wait
sudo tail -n 60 /var/log/cloud-init-output.log
cd /opt/aguafix
docker compose ps -a
sudo journalctl -u aguafix-ddns -b --no-pager
curl --fail http://localhost/
```

Comprobar que PostgreSQL está healthy, que migrations terminó con código 0 y que la API responde. No-IP devuelve good o nochg con la IP. Para badauth, revisar los datos de la DDNS Key con I3. Para nohost, revisar la asociación entre llave y hostname. Desde otra computadora, comparar el DNS con la IP del output, crear un reporte con foto y comprobar el objeto en S3 y su visualización desde el front.
