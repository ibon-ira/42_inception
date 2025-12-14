# User and Administrator Guide for the Inception Project

This document is designed for end-users, system administrators, and support staff who need to interact with the **Inception** service stack.

---

## 1. Provided Stack Services

The Inception project is a fully isolated web server environment (containerized) that provides a **Content Management System (CMS)** platform using **WordPress**.

The stack consists of three core services that work together over an internal Docker network:

| Service       | Role                 | Function                                                                                                              |
| ------------- | -------------------- | --------------------------------------------------------------------------------------------------------------------- |
| **Nginx**     | Web Server & Gateway | It is the single entry point for the user. It handles security (SSL/HTTPS) and routes traffic to the correct service. |
| **WordPress** | Application Platform | Runs the WordPress PHP code using PHP-FPM. This is where all the website's content resides.                           |
| **MariaDB**   | Database             | Stores all website information: posts, configurations, users, and encrypted credentials.                              |

---

## 2. Starting and Stopping the Project

The project is managed using the **Makefile** located in the root directory.

### A. Start the Project (Build and Run)

To build all images, create the network and volumes, and bring all services online:

```bash
make all
```

If the project has already been built and was only stopped:

```bash
make up
```

### B. Stop the Project (Preserving Data)

To stop the containers and network while keeping all WordPress and MariaDB data intact for a future restart:

```bash
make down
```

### C. Full Reset (Data Deletion)

> **Warning**: If you need to erase the database, users, and WordPress files to start from scratch, use the full cleanup command:

```bash
make fclean
make all
```

---

## 3. Website and Administration Panel Access

The site is configured to be accessible exclusively via the secure protocol **HTTPS** on the standard port **443**.

### A. Website Access

To access the public homepage, use the URL defined in your `.env` file (the `DOMAIN_NAME` variable):

```text
https://[YOUR_DOMAIN_NAME]
```

**Example:**

```text
https://iboiraza.42.fr
```

> **Note**: You may need to accept a security warning in your browser the first time, as the project uses a self-signed SSL certificate.

### B. Administration Panel Access (WP-Admin)

To log in as an administrator and manage content, access the WordPress administration URL:

```text
https://[YOUR_DOMAIN_NAME]/wp-admin
```

---

## 4. Locating and Managing Credentials

All essential credentials for the database and initial users are defined in a single location: the `.env` file in the project's root directory.

| Credential     | Variable in `.env`                      | Purpose                                                               |
| -------------- | --------------------------------------- | --------------------------------------------------------------------- |
| Domain         | `DOMAIN_NAME`                           | The public access URL.                                                |
| DB Root        | `MYSQL_ROOT_PASSWORD`                   | Password for the MariaDB root superuser (only accessible internally). |
| DB User        | `MYSQL_USER` / `MYSQL_PASSWORD`         | Credentials WordPress uses to connect to MariaDB.                     |
| WP Admin       | `WP_USER` / `WP_PASSWORD`               | Credentials for the primary WordPress administrator user.             |
| Secondary User | `WP_AUTHOR_USER` / `WP_AUTHOR_PASSWORD` | Credentials for the secondary WordPress user (created for testing).   |

> **Important**: Never share the `.env` file in insecure environments.

---

## 5. Verifying Service Health

To ensure the project's health, you can use the following verification commands.

### A. Check Container Status

This command lists all active Docker containers:

```bash
sudo docker ps
```

**Correct Output**: You should see three containers (`nginx`, `wordpress`, `mariadb`) with the state **Up (Healthy)** or simply **Up [time]**.

### B. Review Specific Service Logs

If a service is failing (e.g., `mariadb` won't start or `nginx` shows a 502 error), you can review the logs to diagnose the issue:

```bash
sudo docker compose logs [service_name]
```

Replace `[service_name]` with `mariadb`, `wordpress`, or `nginx`.

### C. Verify Internal Connectivity

To ensure the database is functioning, you can access the MariaDB container and list the databases.

Access the MariaDB shell:

```bash
sudo docker exec -it mariadb bash
```

Connect to the SQL client (use your DB user and password):

```bash
mysql -u $MYSQL_USER -p
```

List the databases:

```sql
SHOW DATABASES;
exit
```

If you can see your database (`db1`) listed, the connection is successful.

