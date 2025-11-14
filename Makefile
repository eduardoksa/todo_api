.PHONY: start test

DOCKER_EXEC_WEB = docker compose exec web
DB_URL_TEST = DATABASE_URL=postgres://postgres:password@db:5432/todo_api_test
RAILS_TEST_ENV = RAILS_ENV=test

start:
	@echo "🔨 Buildando containers..."
	docker compose build
	docker compose up -d
	@echo "⏳ Aguardando containers..."
	@sleep 10
	@echo "🗃️ Configurando banco de dados..."
	$(DOCKER_EXEC_WEB) bundle exec rails db:drop db:create db:migrate
	@echo "🌱 Executando seeds..."
	$(DOCKER_EXEC_WEB) bundle exec rails db:seed
	@echo "🧪 Configurando banco de teste..."
	$(DOCKER_EXEC_WEB) bash -c "$(DB_URL_TEST) $(RAILS_TEST_ENV) bundle exec rails db:drop db:create db:migrate"
	@echo "✅ Projeto rodando em http://localhost:3000"
	@which xdg-open > /dev/null 2>&1 && xdg-open http://localhost:3000 || echo "📱 Abra manualmente: http://localhost:3000"

test:
	@echo "🧪 Rodando testes..."
	$(DOCKER_EXEC_WEB) bash -c "$(DB_URL_TEST) $(RAILS_TEST_ENV) bundle exec rspec"
	@echo "✅ Testes concluídos!"