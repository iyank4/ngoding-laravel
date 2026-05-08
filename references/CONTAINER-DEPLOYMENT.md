# Container Deployment Reference

Prefer container-based deployment for enterprise Laravel systems unless the organization has a stronger existing platform standard.

## Docker Baseline

Recommended production image traits:

- pinned PHP version compatible with Laravel 12 or 13;
- required PHP extensions installed explicitly;
- Composer install with `--no-dev --prefer-dist --optimize-autoloader`;
- frontend assets built in a separate Node stage when applicable;
- non-root runtime user where platform allows;
- writable paths limited to `storage/` and `bootstrap/cache/`;
- healthcheck endpoint or command;
- no secrets baked into the image.

Runtime process should be explicit:

- web process: PHP-FPM, RoadRunner, FrankenPHP, Octane, or platform standard;
- queue workers: separate container/process;
- scheduler: separate cron/scheduler container or Kubernetes CronJob;
- horizon/reverb/octane: separate workload when used.

## Docker Compose

Use Compose for local integration and staging-like verification:

- app, queue, scheduler, database, cache, mail catcher, search, and object storage as needed;
- `.env.example` documents variables, but real secrets stay outside source control;
- volumes are intentional and do not mask production-only build behavior.

## Kubernetes

Use Kubernetes when the team needs orchestration, horizontal scaling, rollout safety, or platform policy enforcement.

Recommended resources:

- Deployment for web;
- Deployment or StatefulSet for workers when needed;
- CronJob for scheduler tasks;
- ConfigMap for non-secret config;
- Secret or external secret operator for sensitive config;
- Service and Ingress/Gateway for routing;
- HorizontalPodAutoscaler where traffic or queue load varies;
- PodDisruptionBudget for critical workloads;
- readiness/liveness/startup probes;
- resource requests and limits;
- rolling update and rollback procedure;
- migrations executed as a controlled Job or release step, not as a side effect of every pod start.

## Release Safety

- Run migrations before or during deployment only after backup and rollback implications are understood.
- For breaking schema changes, use expand-contract rollout.
- Verify cache/config/route/view optimization commands:
  - `php artisan config:cache`
  - `php artisan route:cache`
  - `php artisan view:cache`
  - `php artisan event:cache` when applicable
- Restart queues after code deploy:
  - `php artisan queue:restart`
- Include post-deploy checks for health, logs, queue backlog, scheduler, critical routes, and error rates.

## Observability

Capture and document:

- structured logs;
- request/error metrics;
- queue depth and failed jobs;
- scheduler failures;
- database latency and slow queries;
- cache/session availability;
- external API error rates;
- alert ownership and escalation path.
