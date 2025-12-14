NAME = INCEPTION
COMPOSE = sudo docker compose -f srcs/docker-compose.yml

CLR_RMV = \033[0m
RED = \033[1;31m
GREEN = \033[1;32m
YELLOW = \033[1;33m
BLUE = \033[1;34m
CYAN = \033[1;36m

all:
	@echo "$(YELLOW)Creating mariadb and wordpress directories$(CLR_RMV)"
	sudo mkdir -p /home/iboiraza/data/mariadb /home/iboiraza/data/wordpress
	sudo chown -R 999:999 /home/iboiraza/data/mariadb
	sudo chown -R $(shell whoami):$(shell whoami) /home/iboiraza/data
	@echo "$(YELLOW)docker compose up --build....$(CLR_RMV)"
	$(COMPOSE) up --build -d

build:
	$(COMPOSE) build --no-cache

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

clean:
	@echo "$(YELLOW)Cleaning INCEPTION environment...$(CLR_RMV)"
	$(COMPOSE) down -v || true
	@sudo docker system prune -af --volumes || true
	@echo "$(BLUE)Deleting data from the mariadb and wordpress directories..$(CLR_RMV)"
	@sudo rm -rf /home/iboiraza/data/mariadb/* /home/iboiraza/data/wordpress/*
	@sudo chown -R $(shell whoami):$(shell whoami) /home/iboiraza/data
	@echo "$(GREEN)Cleanup complete. Environment ready to rebuild.$(CLR_RMV)"

fclean: clean
	@sudo rm -fr /home/iboiraza/data /home/iboiraza
	@echo "$(RED)Removing project images...$(CLR_RMV)"
	@$(COMPOSE) down --rmi all || true
	@echo "$(GREEN)Image environment reset for INCEPTION.$(CLR_RMV)"

re: fclean all

.PHONY: all build up down clean fclean re
