# educa-swarm

Despliegue distribuido con Docker Swarm de la Biblioteca Digital EDUCA+.
Asignatura: Java: Diseño y Construcción de Soluciones Nativas en Nube

## Qué contiene
Un clúster de dos nodos (manager y worker) que ejecuta cuatro microservicios Spring Boot
y una base de datos MySQL, definidos en un único archivo de stack.

| Servicio | Puerto | Réplicas | Imagen (Docker Hub) |
|---|---|---|---|
| ms-usuarios | 8081 | 2 | mathiasbaltazar/ms-usuarios:1.0.0 |
| ms-catalogo | 8082 | 2 | mathiasbaltazar/ms-catalogo:1.0.0 |
| ms-prestamos | 8083 | 2 | mathiasbaltazar/ms-prestamos:1.0.0 |
| ms-recursos-digitales | 8084 | 1 | mathiasbaltazar/ms-recursos-digitales:1.0.0 |
| mysql | interno | 1 (en el manager) | mysql:8.0 |

## Estructura
```
docker-stack.yml      Definición del stack (servicios, réplicas, red overlay)
init-db/init.sql      Crea una base de datos por microservicio
scripts/              Scripts de inicialización, unión de nodos, despliegue y escalado
.env.example          Plantilla de la contraseña de MySQL
```

## Requisitos
- Dos servidores Linux con Docker instalado (por ejemplo, instancias EC2 con Ubuntu).
- Security Group con SSH (22) y los puertos de los servicios (8081-8084) abiertos al exterior.
- Entre los nodos, abiertos solo para el propio grupo: 2377/tcp, 7946/tcp, 7946/udp y 4789/udp.

## Paso a paso

### 1. Inicializar el manager
En el servidor que será el manager:
```bash
git clone https://github.com/mathiasAla/educa-swarm.git
cd educa-swarm
sudo bash scripts/01-init-manager.sh
```
El script inicia el clúster e imprime los comandos para unir un worker y un manager.

### 2. Añadir un nodo worker
En el segundo servidor, con el comando que imprimió el paso anterior:
```bash
sudo bash scripts/02-join-node.sh <TOKEN_WORKER> <IP_PRIVADA_DEL_MANAGER>
```

### 3. Añadir otro nodo manager (opcional)
En el manager actual, obtén el token con `sudo docker swarm join-token manager` y en el nuevo servidor:
```bash
sudo bash scripts/02-join-node.sh <TOKEN_MANAGER> <IP_PRIVADA_DEL_MANAGER>
```

### 4. Verificar el clúster
```bash
sudo docker node ls
```
Deben verse los nodos en estado `Ready`, uno de ellos como `Leader`.

### 5. Desplegar
En el manager, crear el archivo `.env` a partir de la plantilla y desplegar:
```bash
cp .env.example .env
nano .env        # cambiar DB_PASSWORD (solo letras y números)
sudo bash scripts/03-deploy.sh
sudo docker stack services educa
```
Esperar a que la columna REPLICAS muestre `2/2` y `1/1`.

### 6. Escalar réplicas
```bash
sudo bash scripts/04-scale.sh ms-catalogo 4
sudo bash scripts/04-scale.sh ms-catalogo 1
```
Para ver dónde corre cada réplica: `sudo docker service ps educa_ms-catalogo`.

### 7. Probar
`http://IP_PUBLICA:8082/api/libros` debe responder `[]` (la base parte vacía).

### 8. Eliminar
```bash
sudo docker stack rm educa
```

## Decisiones técnicas
- **Red overlay:** los servicios se encuentran por su nombre (por ejemplo, `ms-prestamos` llama a
  `http://ms-usuarios:8081`) y Swarm reparte las peticiones entre las réplicas.
- **Réplicas:** dos réplicas de los servicios principales dan disponibilidad si un contenedor falla.
- **Actualización con rollback:** `update_config` actualiza de a una réplica y revierte si falla.
- **Reinicio automático:** `restart_policy` reinicia los contenedores que se caen.
- **Límites de memoria:** evitan que un servicio consuma toda la RAM del nodo.
- **Definición en un archivo:** el sistema completo queda versionado en Git.
- **Limitación conocida:** MySQL es una sola instancia, con un volumen en el manager. Si ese nodo cae,
  la base queda fuera. Una mejora posible es un servicio de base de datos administrado.

## Control de versiones
Ramas: `main` (versión estable), `develop` (integración) y `feature/*`, integradas mediante Pull Request.