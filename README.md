# Sentiment API в Kubernetes

Учебное приложение для анализа тональности текста. Java 21, Spring Boot 3.4, Actuator, Prometheus, Grafana, Minikube. Модель — наивный байесовский классификатор, обучаемый на небольшом встроенном наборе примеров (русский и английский языки). Не предназначен для оценки качества промышленного NLP.

## Запуск на macOS (Apple Silicon / Intel)

1. Установить и запустить Docker Desktop: https://www.docker.com/products/docker-desktop/ . В Settings → Resources выделить примерно 10 ГБ RAM и 4 CPU, если позволяет компьютер. При нехватке памяти заменить `8192mb` на `4096mb` в `scripts/deploy.sh`, при необходимости `--nodes=2` на `--nodes=1` (указать изменение в отчёте). При наличии другого кластера он не удаляется.
2. В терминале из папки проекта:

```sh
brew install minikube kubectl helm
bash scripts/deploy.sh
```

Скрипт создаёт отдельный профиль `sentiment-lab`, собирает образ, запускает тесты Maven, загружает образ на узлы, применяет YAML, ставит мониторинг и дашборд. Если Docker Desktop не запущен, сначала открыть его. При конфликте существующего профиля проверить `minikube profile list`.

## Проверка и скриншоты для отчёта

Выполнить по порядку. Снимки экрана на Mac: Cmd+Shift+4, выделить терминал или окно браузера.

1. Инфраструктура: `minikube -p sentiment-lab status; kubectl get nodes -o wide`.
2. Образ и API: `docker image ls sentiment:1.0.0; bash scripts/check.sh`. В выводе есть ответы API и заголовки `X-Pod-Name` разных реплик. Логи сохраняются в `evidence/` (не публикуются по умолчанию).
3. Ресурсы: `kubectl -n sentiment get deploy,pods,svc,ingress,hpa -o wide`.
4. Ingress и LoadBalancer: в отдельном терминале оставить `minikube -p sentiment-lab tunnel`. В другом: `curl -i 'http://127.0.0.1/api/sentiment?text=hello'` и `kubectl -n sentiment get svc`. Если Ingress недоступен через tunnel, проверить его через `kubectl -n ingress-nginx port-forward svc/ingress-nginx-controller 18081:80` и `curl -i 'http://127.0.0.1:18081/api/sentiment?text=hello'`. Для LoadBalancer использовать фактический EXTERNAL-IP из `kubectl get svc` и порт 8080; tunnel должен работать.
5. Prometheus: `kubectl -n monitoring port-forward svc/prometheus-kube-prometheus-prometheus 9090:9090`. Открыть http://localhost:9090/targets — найти `sentiment` (UP).
6. Grafana: в отдельном терминале `kubectl -n monitoring port-forward svc/prometheus-grafana 3000:80`. Пароль: `kubectl -n monitoring get secret prometheus-grafana -o jsonpath='{.data.admin-password}' | base64 -D; echo`. Открыть http://localhost:3000, логин `admin`, Dashboards → Sentiment API.
7. Нагрузка: `bash scripts/load.sh` (3 минуты, watch остаётся до Ctrl+C). Дождаться обновления CPU и реплик; сделать снимок HPA, затем дашборда Grafana с графиками. Для остановки раньше: `kubectl -n sentiment delete job sentiment-load`. Если число реплик не выросло, проверить `kubectl -n sentiment top pods` и `kubectl -n sentiment describe hpa sentiment`, дождаться метрик, увеличить число параллельных циклов в `scripts/load.sh` и повторить. Не выдавать ожидаемое масштабирование за измеренное.

Проверка через port-forward удобна для API, но не доказывает балансировку: для неё `check.sh` выполняет запросы к Service внутри кластера. Значение CPU в HPA — относительно requests, а не limits. При отсутствии данных p95 нужно создать трафик и подождать минимум минуту.

## Файлы

- `src/` — приложение, модель и тесты.
- `Dockerfile` — сборка в два этапа и компактный runtime jlink.
- `k8s/app.yaml` — Namespace, Deployment, LoadBalancer, Ingress, HPA.
- `k8s/monitor.yaml`, `monitoring-values.yaml`, `dashboard.yaml` — мониторинг.

## Публикация

Создать пустой публичный репозиторий GitHub `sentiment-k8s`, затем из папки проекта:

```sh
git init -b main
git add .
git commit -m "Add sentiment API and Kubernetes deployment"
git remote add origin https://github.com/ВАШ_ЛОГИН/sentiment-k8s.git
git push -u origin main
```

Вставить фактическую ссылку в отчёт. После проверки остановить лабораторный кластер: `minikube -p sentiment-lab stop`.
