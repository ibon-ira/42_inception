# Inception Project

This project has been created as part of the 42 curriculum by **iboiraza**.

---

## Description

The Inception project is designed to introduce the foundational concepts of containerization and orchestration using Docker. Its primary goal is to build a fully functional, isolated web application environment comprising three distinct services: a web server (**Nginx**), an application server (**WordPress with PHP-FPM**), and a relational database (**MariaDB**).  

All these services run in separate containers and are managed with **docker-compose**. They communicate through a custom Docker network, and the final result is a secure WordPress site available only over HTTPS.

---

## Instructions

This project uses a **Makefile** to simplify the setup, build, and management of the Docker-based infrastructure. Below are the available commands:

- `make` – Build everything.  
- `make build` – Rebuild everything.  
- `make up` – Start the containers.  
- `make down` – Stop and remove the running containers.  
- `make clean` – Remove containers, volumes, unused Docker data, and clear database/WordPress files.  
- `make fclean` – Remove all data, directories, and project images.

---

## Resources

I personally found the documentation from the GitHub user **Frostman1** very useful.  
I also recommend reading the official documentation of Docker, MariaDB, and—most importantly—asking your 42 peers whenever you get stuck.

**GitHub reference:**  
[https://github.com/Forstman1/inception-42](https://github.com/Forstman1/inception-42)

---

## Project Description

Docker is used in this project to create an isolated, reproducible, and modular environment for running a small web stack. Each service runs in its own container:

- **Nginx:** Serves as the web server and handles HTTPS connections.  
- **WordPress with PHP-FPM:** Handles the application logic for the website.  
- **MariaDB:** Provides a relational database for storing WordPress data.

Containers are orchestrated with **docker-compose**, which allows defining all services, networks, and volumes in a single YAML file (`srcs/docker-compose.yml`). This ensures that the entire stack can be built, started, stopped, and removed consistently, without manual configuration.

---

### Virtual Machines vs Docker

Virtual Machines (VMs) emulate an entire operating system, including a full kernel, which makes them heavier on resources and slower to start. They provide strong isolation between systems. Docker containers, on the other hand, share the host kernel, making them lightweight, fast to start, and ideal for modular applications like this web stack. While container isolation is slightly weaker than VMs, the benefits of speed, portability, and reproducibility make Docker the preferred choice for this project.

---

### Secrets vs Environment Variables

Environment variables are simple to use and suitable for non-sensitive configurations, but they can be exposed in logs or process lists. Docker secrets are encrypted and only available to the container when needed, making them ideal for passwords, API keys, or other sensitive data. In this project, environment variables are used for general configuration, while secrets are recommended for sensitive information in production.

---

### Docker Network vs Host Network

A Docker network (bridge) allows containers to communicate in an isolated environment separate from the host. It is safer and provides controlled communication between services. Using the host network exposes containers directly to the host, which can be faster but less secure. In this project, a custom Docker bridge network is used to isolate services while enabling internal communication.

---

### Docker Volumes vs Bind Mounts

Docker volumes are managed by Docker and are portable, stable, and suitable for production storage. Bind mounts map host directories directly into containers, which is useful for development because you can access and modify files in real time. In this project, bind mounts are used to store WordPress and MariaDB data under `/home/USERNAME/data/` so the data persists even when containers are rebuilt.

