# Writing a recipe

This page is for people who write or fix recipes. What this repository is and how an engine uses it: [README](README.md).

## Adding or fixing a recipe

1. Create the directory for the repository's address, for example `github.com/acme/notes/`. Write it in lowercase: the engine lowercases the address before it looks.
2. Write `panelalpha.yaml`. Start it with the schema line, so your editor checks the keys against [`_schema.json`](_schema.json):

   ```yaml
   # yaml-language-server: $schema=../../../_schema.json
   description: >-
     What this application needs and why.
   extends: compose
   ```

3. Add `README.md`: what the application needs that the engine cannot work out, and how the recipe gives it.
4. Add only the hooks, overrides and files the application needs: [What a recipe holds](#what-a-recipe-holds).
5. Test it on an engine. Copy the directory into `/opt/panelalpha/shared-hosting/core/storage/recipes/local/<host>/<owner>/<repo>/` and deploy the repository. A recipe there wins over the downloaded one: [Which recipe is used](README.md#which-recipe-is-used).
6. Open a merge request into `master`.

Every merge into `master` is published to GitHub, and engines pick it up within a day.

Before you call a recipe done, check that the first deploy signs in, that a redeploy keeps the data and that nothing in it is the same on every account: [Secrets derived from the install path](#secrets-derived-from-the-install-path).

## What a recipe holds

```
github.com/wordpress/wordpress/
  README.md                                what this app needs and why
  panelalpha.yaml                          required: description, extends, manifest keys
  hooks/precheck.sh                        before the clone
  hooks/prepare.sh                         after the clone, before the build
  overrides/entrypoint.sh                  replaces the generated entrypoint
  overrides/app.sh                         user management and SSO
  overrides/docker-compose.yml             replaces the project's compose file
  overrides/docker-compose.override.yml    layers over it
  files/<path>                             copied into the project at <path>
```

A recipe has the same shape as the `.panelalpha/` directory a repository can ship itself.

| File | When it runs | Purpose |
|---|---|---|
| `panelalpha.yaml` | Read on every deploy | **Required.** A platform manifest with extra keys. It uses the same keys as the engine's platform manifests (`core/resources/apps/<id>/panelalpha.yaml` in [panelalpha-engine](https://github.com/panelalpha/panelalpha-engine)): a `description`, `extends:` (the shipped recipe this application is an instance of), any manifest key that overrides it, `env:`, `requires:` and staged `commands:` |
| `hooks/precheck.sh` | Before `git clone` | Checks prerequisites, such as disk space |
| `hooks/prepare.sh` | After the clone, before `docker compose up` | Generates config, sets credentials and prepares a database. It must create a compose file when neither the repository nor `overrides/` ships one |
| `overrides/docker-compose.yml` | After the clone | Replaces the repository's own compose file and stashes anything that would shadow it. The repository's committed `docker-compose.override.yml` is not layered over it; one that the prepare hook or `files/` writes is. It is written before the prepare hook runs, so the hook can rely on it |
| `overrides/docker-compose.override.yml` | After the clone | Layers over the repository's own compose file. Prefer this one: the upstream file is never modified |
| `overrides/entrypoint.sh` | When the container starts | Replaces the generated entrypoint outright: no `install`, no `upgrade`, no `start` and no serve command |
| `overrides/app.sh` | On demand | Called by the engine to manage the application (`info`, `install`, `users:list`, `users:add`, `users:delete`, `users:reset-password`, `users:sso`). When a file it needs is missing, it prints `MISSING_SNIPPET` to stderr and exits 1, so the engine can reinstall the file and try again |
| `files/<path>` | After the clone | Copied as is to `<path>` inside `~/project/`. Parent directories are created. Installed again when `overrides/app.sh` reports `MISSING_SNIPPET` |

The account's `~/.panelalpha` directory is where hooks keep what must survive a redeploy. It is 0700 and also holds the engine's own files (`app-credentials.env`, tunnel tokens). **Bind only the subdirectory or file a service needs** (`../.panelalpha/<app>:/pa-data/<app>`), never the whole directory. Create that subdirectory in `hooks/prepare.sh` so the account owns it: Docker creates a missing bind source as root.

---

## Integration guide

### The app.sh contract

The engine calls `overrides/app.sh <command> [args...]` and expects:

- **stdout**: one JSON value (object or array) on success
- **stderr**: a JSON object `{ "error": "message" }` on failure, with exit code 1
- **exit code 0** on success

The engine may call these commands:

| Command | Arguments | Expected stdout |
|---|---|---|
| `info` | none | JSON array of the supported command names, for example `["users:list","users:add","users:sso","install"]` |
| `roles:list` | none | JSON array of the role names the app supports, for example `["admin","editor"]` |
| `install` | `<url> <title> <admin_user> <admin_email> <admin_password>` | `{ "id": "<adminUserId>" }` |
| `users:list` | none | JSON array of `{ "id", "username", "email", "role" }` objects (`email` may be `""` when the app has no email field) |
| `users:add` | `<login> <email> <password> <role>` | `{ "id": "<newUserId>" }` |
| `users:delete` | `<userId> [<reassignUserId>]` (the user who receives the deleted user's content, when the app has any) | `{ "success": true }` |
| `users:reset-password` | `<userId> <newPassword>` | `{ "success": true }` |
| `users:sso` | `<userId>` | one of the SSO answers below |

List in `info` only the commands the app supports. The engine does not call a command that is not listed.

#### SSO answers

There are three. Choose the one that fits the app's sign-in.

**A. The app returns a complete URL.**

```json
{ "url": "https://app.example.com/some/login?token=abc" }
```

Use it when the app has its own login endpoint that accepts a token in the URL, such as WordPress `?panelalpha_sso=` handled by an mu-plugin. The engine passes the URL to the browser unchanged.

**B. The app returns a cookie.**

```json
{ "cookie": "session", "value": "abc123", "redirect": "/dashboard" }
```

Use it when the app keeps a server-side session cookie that can be written directly. The engine stores the cookie and its value, issues a short-lived single-use token and redeems it at `/panelalpha-sso` on the user's domain. That page sets the cookie and redirects to `redirect`. The app never needs to know about the handshake.

**C. The app returns a path, and the engine adds the domain.**

```json
{ "path": "/sso?token=abc&url=%2Fdashboard" }
```

Use it when the app has its own SSO page but the helper runs inside the container and cannot know the public domain. The engine puts `scheme://user-domain` in front of `path`. `path` must start with `/` and carry every query parameter.

---

### Choosing how to manage the app

Keep `overrides/app.sh` as small as you can. Go through these in order and take the first that works.

#### 1. The app's own CLI commands

Check whether the app ships CLI tools for listing, creating and deleting users and for resetting a password. If they work without a running server, call them from `overrides/app.sh` through `docker compose exec`.

Use it when the app's CLI covers most or all of the operations.

#### 2. Custom CLI commands

When the app has a CLI that does not expose what you need, check whether you can add commands to it without changing its code, for example through a `commands/` directory or a plugin entrypoint. Prefer this to the web API.

Use it when the app's CLI can be extended without modifying its core.

#### 3. The REST API, with sign-in derived from the container

A REST API is versioned and stable, so use it when the app has one. The hard part is signing in without stored credentials. Look for a way to get a token from the CLI side:

- Derive a valid token from a secret already in the container (an environment variable, a config file or the database), with the same logic the app uses itself.
- Some apps have an unauthenticated setup or owner endpoint on first start that hands out the first credentials.

**Do not store admin credentials in environment variables or `.env` files.** If the user removes them, every operation breaks. Derive the sign-in from secrets the app generates itself, such as encryption keys or config files it writes to its data volume.

**Umami.** The helper reads `APP_SECRET` from the container's environment, repeats Umami's AES-256-GCM token logic in about 40 lines of Node.js and calls the official `/api/*` endpoints. No credentials are stored anywhere.

**n8n.** The helper reads the encryption key n8n generates on first start into `/home/node/.n8n/config` in its data volume. It derives the JWT signing secret the way n8n's own `JwtService` does, reads the owner from SQLite and creates a valid `n8n-auth` cookie. No environment variables are needed.

Use it when the app has a REST API, the sign-in can be derived from secrets the app generates and the app has no useful CLI commands.

#### 4. A plugin or extension

When the app is interpreted (PHP, Python, Ruby) and has a plugin or hook system, add a file that registers the endpoints or CLI commands you need. The plugin runs inside the app, so you do not have to repeat any of its sign-in logic.

**WordPress.** A must-use plugin, loaded from `wp-content/mu-plugins/`, registers an SSO handler and also works as a CLI tool.

Use it when the app is interpreted, has a plugin system and the REST API cannot be signed in to without stored credentials.

#### 5. The database directly

Read or write the database only when nothing else works. **An upgrade that changes the schema can break this without a word.**

**listmonk.** A compiled Go binary with no plugin system. Its API needs valid credentials and has no setup endpoint. `overrides/app.sh` connects to PostgreSQL with `psql` and reads and writes the `users` and `sessions` tables directly.

Use it when the app is compiled, has no way to sign in to its API, has no plugin system and has a simple, stable schema. Name the columns you rely on in a comment, so a schema change shows up in testing.

---

### Changing docker-compose.yml

Add a `./docker-compose.override.yml` file instead of patching the upstream `docker-compose.yml` with `sed`.

Docker Compose merges `docker-compose.override.yml` from the project directory by itself. That means:

- The upstream file is never modified, so `git pull` keeps working.
- The override is one small file you can read on its own.
- `overrides/app.sh` can report `MISSING_SNIPPET` to have it installed again.

The override works only when Docker Compose runs from the project directory, not with an explicit `-f` path. The engine runs it with `--project-directory ~/project`.

Ship a full `overrides/docker-compose.yml` only when the upstream compose file cannot be used at all, for example a development-only file with bind mounts to the source code, as n8n and Cal.diy have.

#### The site's address

Under the compose strategy, every service that is not a database gets `PA_PUBLIC_URL` (`https://<domain>`) and `PA_PUBLIC_HOST` (`<domain>`) in its environment, unless it sets them itself.

In the compose file the engine runs (the repository's own, or `overrides/docker-compose.yml`), `${PA_PUBLIC_URL}` and `${PA_PUBLIC_HOST}` inside an `environment:` value are replaced before the stack starts. `ORIGIN: ${PA_PUBLIC_URL}` needs no entrypoint wrapper.

Compose layers `docker-compose.override.yml` itself, so the engine does not rewrite it. There, read the variable from the container's environment.

An empty `ORIGIN`, `URL`, `PUBLIC_URL`, `BASE_URL`, `APP_URL`, `ASSET_URL` or `SITE_URL` is filled with the address as well.

Under the framework strategies (`laravel`, `php`, the Node, Python and Ruby recipes and a repository `Dockerfile`) the engine writes the compose file itself. `${PA_PUBLIC_URL}` and `${PA_PUBLIC_HOST}` in the manifest's `env:` are replaced the same way before it is written, so `SESSION_DOMAIN: '${PA_PUBLIC_HOST}'` reaches the container as the site's host. `env:` is the service's `environment:`, so it also wins over the `.env` the project ships (`env_file`).

---

### The routed port of a compose recipe (`port`)

The compose strategy routes the site to the port it reads from the compose file, and it never picks a datastore's port. A service whose image is `qdrant/qdrant`, `minio/minio` or `couchdb`, or a port such as 6333, counts as a sidecar.

When the application is that product, say so in the recipe's `panelalpha.yaml` with `extends: compose` and `port:`. The engine then routes the port you give instead of the one it found, and uses the recipe's own `overrides/docker-compose.yml` even when every service in it is a datastore image. Publish the port in that compose file.

---

### The PHP frontend build (`frontend_build`)

After Composer, a PHP application gets a Node pass on the host. The engine installs the dependencies in `package.json` (with the lockfile, a cache and an image with git when a dependency is a repository) and runs its `build` script. With no `build` script there is no pass.

`frontend_build` changes that, for `runtime: php` only:

| Value | Effect |
|---|---|
| absent | the rule above |
| `false` | no Node pass at all. Use it when the repository commits its compiled assets (Crater's `public/build`) and its lockfiles no longer install |
| `"<command>"` | the usual install, then this command instead of the `build` script, even when `package.json` has no scripts. It runs on every deploy, including one where a `node_modules` cache hit skipped the install: grocy's `yarn install` fills `public/packages` again after a fresh clone. A yarn 1 command needs `--ignore-engines`, as the engine's own install has it |

Do not edit `package.json` from `hooks/prepare.sh` to get either effect.

---

### The application's login (`credentials`)

An application seeded with an admin login declares what it needs. The engine generates the values, keeps them on the project and shows them to the customer:

```yaml
credentials:
  login_path: /login                          # optional; login_url = public URL + this
  adopt_from: .panelalpha/sonarr/admin.env    # optional; relative to the account home
  fields:
    SONARR_ADMIN_USER: {kind: username, value: admin}
    SONARR_ADMIN_PASSWORD: {kind: password}
```

| Kind | Value |
|---|---|
| `username` | `value`, or `admin` |
| `email` | `value`, or `admin@example.com` |
| `password` | generated: 24 letters and digits, with at least one upper case letter, one lower case letter and one digit. `symbol: true` adds one of `-_!`. `value` is refused |

A `username` or `email` value may contain these placeholders, filled once when the value is first stored:

- `{random}`: 8 hex characters
- `{host}`: the account's domain
- `{email}`: the email the project was created with, or `admin-{random}@{host}` when it has none

`value: "{email}"` makes the customer's own address the login.

On every deploy and rebuild, before `hooks/prepare.sh` runs, the engine writes `~/.panelalpha/app-credentials.env` (0600, owned by the account). A compose service reads it with `env_file: ../.panelalpha/app-credentials.env`, a hook with `. ~/.panelalpha/app-credentials.env`.

Each field gets its value like this:

- A stored value is kept.
- A field with no stored value takes it from `app-credentials.env` itself or from `adopt_from`, when either sets it. An account that a recipe seeded before the engine owned the login keeps its password this way.
- Otherwise the engine generates it.
- A field that the project's own `env_vars` set takes that value.
- A field that is no longer declared is dropped.

`GET /projects/{name}/app-credentials` returns the values, and `GET /projects/{name}` says that they exist. Passwords are masked in the deploy log and in telemetry.

Seed only when the application has no user yet, so a password changed in the application stays changed. The API keeps returning the seeded one. Do not generate a password in `hooks/prepare.sh` any more.

**A seed that writes a password hash itself must write the format the application verifies.** Hash with the application's own hasher (its CLI, or its runtime in its own image) when you can. A hash made elsewhere has to match the application's verifier, not only its algorithm, and bcrypt has several prefixes:

- Bun's `Bun.password.verify` accepts `$2b$` and argon2.
- It does not accept `$2a$` (pgcrypto's `crypt(…, gen_salt('bf'))`) or `$2y$` (PHP `password_hash`, `htpasswd -B`). It returns false, the login answers 401 and nothing else says why. Measured on Superstreamer's API with Bun 1.2.4.
- The bcrypt computation is the same for these prefixes, so `'$2b$' || substr(crypt(pw, gen_salt('bf', 10)), 5)` is accepted.

A seed should sign in once with the generated login and exit non-zero when it cannot. A wrong hash then fails the deploy instead of shipping a login that does not work.

---

### The clone's depth and submodules (`git`)

A deploy clones the repository at depth 1: one branch, no history and no tags. A build that takes its version from tags (`git describe --tags`, goreleaser, setuptools-scm, a Makefile's `$(shell git describe)`) then fails with `fatal: No names found, cannot describe anything`. For such a repository:

```yaml
git:
  history: full     # default: shallow
```

After the clone, the engine fetches the whole history of the branch and every tag (`git fetch --unshallow --tags`) on every deploy. It works from a recipe here and from a repository's own `.panelalpha/`. Leave it out for every other repository: the full history of a large project is tens of megabytes and many seconds.

Submodules are fetched after the clone and again on every redeploy (a pull, a branch change, a push), at the commits the checkout records. A pull that moves a submodule pointer deploys the new commit.

A submodule that cannot be fetched (a private one the project's git token cannot read, or a commit that is gone) is left out with a warning that names it, and the deploy goes on. Only a rebuild that would drop a copy the running app has fails, as `submodule-fetch-failed`.

When the application needs only some submodules, name them:

```yaml
git:
  submodules: [packages/client-area]   # default: every submodule; [] fetches none
```

Each path is fetched with its own submodules. The paths are the ones `.gitmodules` names, relative to the repository.

---

### An HTTPS-only application port (`port_scheme`)

The account's web server reaches the application over plain HTTP. An application that serves only TLS on its port, such as UniFi Network Application on 8443 with a self-signed certificate, declares it next to `port:`:

```yaml
port_scheme: https
```

The project's generated proxy rules for ports 80 and 443 then use an `https` upstream, without checking the application's certificate. No nginx sidecar to encrypt again is needed. `http` (or no key) is the default.

It works for a compose recipe too, next to its `port:`, without turning the recipe into a manifest. The value is stored on the project at every deploy, so a redeploy, a domain rename or a later rule sync keeps it.

---

### Secrets derived from the install path

Every account's checkout is mounted at `/app`. **Any value an application derives from its own location is the same on every account.** On a normal host two installations are two directories. Here they are not.

Look for it before you call a recipe done: `realpath(`, `__DIR__`, `getcwd()` or `$_SERVER['DOCUMENT_ROOT']` feeding a salt, key, token, session name, cache namespace or lock name. Known cases:

- Kirby's content salt is `realpath()` of `content/`, and it keys the tokens that guard private media. A token made on one account is valid on another.
- Atheos names its session cookie `md5(BASE_PATH)`, which is `md5("/app")` everywhere.

When you find one, give the app `PA_INSTANCE_SECRET` (or a hash of it per purpose) through its own config. The engine sets it in the generated app service: 64 hex characters, one per account, stable across deploys and wipe rebuilds.

A repository's own compose services and Railpack builds do not get it. There, generate a value per account (`openssl rand -hex 32`) and keep it in `~/.panelalpha/`, not in `~/project`. **A wipe rebuild clears `~/project`, and a secret generated again next to data that survived is lost for good.**
