# Developer Technical Guide for the Inception Project

This document provides a technical guide for developers who need to understand, maintain, debug, and extend the **Inception** project.

---

## 1. Environment Setup from Scratch

### Prerequisites

To set up and run the Inception stack, the host environment must meet the following minimum requirements:

* **Operating System**: Linux distribution (e.g., Debian, Ubuntu, VM-based 42 environment).
* **Docker Engine**: Installed and running (version **20.10+** recommended).
* **Docker Compose**: Installed (usually bundled with modern Docker installations).
* **sudo Access**: Required for managing Docker, network configurations, and file permissions on data volumes.
* **Host Configuration**: The local `/etc/hosts` file must be updated to map the container IP (or `127.0.0.1` if using port mapping) to the defined `$DOMAIN_NAME`.

---

## 2. Configuration Files and Secrets

All critical configuration is managed via external files, ensuring a clean separation of configuration from container images.

### A. `.env` File (Secrets Management)

The `.env` file, located at the repository root, holds all sensitive credentials and environment variables. These variables are automatically injected into the `docker-compose.yml` file and subsequently into the respective container environments.

| Variable Type  | Variables                                        | Container Impacted          |
| -------------- | ------------------------------------------------ | --------------------------- |
| Domain / URL   | `DOMAIN_NAME`                                    | Nginx, WordPress            |
| DB Credentials | `MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_DATABASE` | MariaDB, WordPress          |
| WP Credentials | `WP_USER`, `WP_PASSWORD`, `WP_EMAIL`             | WordPress (initial install) |

### B. Dockerfiles

Each service has a dedicated **Dockerfile** within the `requirements/` directory.

* **`requirements/mariadb/Dockerfile`**
  Installs MariaDB, copies the custom `init_mariadb.sh` entrypoint, and ensures necessary permissions are set.

* **`requirements/wordpress/Dockerfile`**
  Installs PHP-FPM, required PHP extensions, the `wp-cli` utility, and sets up the `init_wordpress.sh` script for application initialization.

* **`requirements/nginx/Dockerfile`**
  Installs Nginx and copies the SSL configuration along with the custom `my.conf` server configuration.

---

## 3. Build and Launch Process

The project is built and launched using the **Makefile**.

### A. Initialization (`make all`)

The `make all` target handles the full setup sequence:

* **Volume Creation**
  Creates the host directories:

  * `/home/iboiraza/data/mariadb`
  * `/home/iboiraza/data/wordpress`

* **Permission Setup**
  Sets required ownership and permissions (`chown`) on the data directories to prevent container I/O errors (e.g., MariaDB requires specific user IDs).

* **Build and Start**
  Executes:

  ```bash
  docker compose up --build -d
  ```

  This process:

  * Builds the three Docker images (`nginx`, `wordpress`, `mariadb`)
  * Creates the custom Docker network
  * Starts the containers

* **Entrypoint Execution**
  The `init_mariadb.sh` and `init_wordpress.sh` scripts run, creating the database, setting up the TLS certificate, and installing WordPress.

### B. Image Management

| Command      | Action                            | Purpose                                                                               |
| ------------ | --------------------------------- | ------------------------------------------------------------------------------------- |
| `make build` | `docker compose build --no-cache` | Force a rebuild of all images, ignoring the cache. Required after Dockerfile changes. |
| `make re`    | `make fclean` then `make all`     | Complete rebuild cycle after major configuration or logic changes.                    |

---

## 4. Container and Volume Management

### A. Core Management Commands

| Command                              | Action                 | Purpose                                                         |
| ------------------------------------ | ---------------------- | --------------------------------------------------------------- |
| `make up`                            | `docker compose up -d` | Starts containers from existing images and volumes.             |
| `make down`                          | `docker compose down`  | Stops and removes containers and network while preserving data. |
| `sudo docker ps`                     | —                      | Check running status, ports, and uptime of containers.          |
| `sudo docker compose logs [service]` | —                      | Debugging; view logs for `nginx`, `wordpress`, or `mariadb`.    |

### B. Accessing Containers for Debugging

To run commands or inspect the filesystem inside a running container:

```bash
# Access the MariaDB container
sudo docker exec -it mariadb bash

# Access the WordPress / PHP-FPM container
sudo docker exec -it wordpress bash
```

### C. Clearing Data and Images

| Command       | Action                                           | Result / Impact                                                                 |
| ------------- | ------------------------------------------------ | ------------------------------------------------------------------------------- |
| `make clean`  | `docker compose down -v` + `rm -rf /data/*`      | Removes containers/network and clears persistent data. Host directories remain. |
| `make fclean` | `make clean` + `rm -fr /data` + `down --rmi all` | **Full reset**. Removes all data, images, and the root data directory.          |

---

## 5. Data Persistence and Storage

The Inception project uses **Bind Mounts** to ensure that data outlives containers and can be managed directly by the host OS.

### A. Persistence Mapping

Defined in `docker-compose.yml`:

| Host Path (Persistence)         | Container Path   | Purpose                                             |
| ------------------------------- | ---------------- | --------------------------------------------------- |
| `/home/iboiraza/data/mariadb`   | `/var/lib/mysql` | MariaDB data: tables, logs, and user information.   |
| `/home/iboiraza/data/wordpress` | `/var/www/html`  | WordPress core files, uploads, themes, and plugins. |

### B. How Persistence Works

* `make all` creates the required host directories.
* Docker bind-mounts these directories inside the containers.
* Any data written to `/var/lib/mysql` or `/var/www/html` is immediately persisted to `/home/iboiraza/data/` on the host.
* Containers and images can be stopped or removed without data loss.
* When the project is restarted (`make up`), containers reuse the existing data automatically.

