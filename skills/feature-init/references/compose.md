# Writing compose.kstack.yaml

The goal: any agent can start the whole app from a clean worktree with one command, while other features run their own copies.

`kstack-stack.sh` uses the feature name as the Compose project name. Containers are called `<feature>-<service>-1`, and each feature gets its own network and volumes.

## Rules

- **Host ports come from variables** named `KSTACK_PORT_<NAME>`, published on `127.0.0.1` only. The script finds a free port for each and sets the variable.
- **Never set** `container_name`, `network_mode: host`, `external: true`, or a fixed `name:` on a volume or network. These make two copies collide.
- **Services talk to each other by service name** and container port, such as `db:5432`. Only the host and the browser use the `KSTACK_PORT_` ports.
- **Give long-running services a healthcheck.** `up` waits for them.
- **Run migrations and seed data as part of startup**, so a new stack is usable straight away.
- **Use safe development defaults.** Do not copy real credentials into the file. If the app needs a real secret, ask the user how to provide it.
- **Reuse** the Dockerfiles and compose files the repo already has where they fit.

`kstack-stack.sh check` reports most of these problems. `up` runs it for you.

## Example

```yaml
services:
  db:
    image: postgres:17
    environment:
      POSTGRES_PASSWORD: dev
    volumes: [db-data:/var/lib/postgresql/data]
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 2s
      retries: 30

  migrate:
    build: .
    command: npm run migrate
    environment:
      DATABASE_URL: postgres://postgres:dev@db:5432/postgres
    depends_on:
      db: { condition: service_healthy }

  web:
    build: .
    command: npm run dev -- --host 0.0.0.0
    environment:
      DATABASE_URL: postgres://postgres:dev@db:5432/postgres
      # The browser runs on the host, so it needs the host port.
      PUBLIC_URL: http://127.0.0.1:${KSTACK_PORT_WEB}
    ports:
      - "127.0.0.1:${KSTACK_PORT_WEB}:3000"
    depends_on:
      migrate: { condition: service_completed_successfully }
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://127.0.0.1:3000/"]
      interval: 2s
      retries: 30

volumes:
  db-data: {}
```

`KSTACK_FEATURE` is also available, for example to show the feature name in the page title.

## Commands

| Command | Use |
|---|---|
| `up` | Build, start, wait until healthy, print addresses |
| `urls` | Print the addresses again |
| `logs web` | Read a service's logs |
| `exec db psql -U postgres` | Run a command in a service |
| `down` | Stop; keeps data volumes |

Add `--feature <name>` straight after the command when you are not in the feature's worktree.
