# Configuration — Environment Variables & Secrets

Single source of truth for every environment variable the Confiance
platform reads. Lives in the orchestration repo (this repo). Update
this file whenever you introduce a new env var anywhere.

- **Never commit real secrets**. `.env`, `.env.local`, `extra/application.yml`
  are all gitignored at the parent level.
- Put real values in `./.env` at the root of this repo — that's what
  `docker-compose` reads automatically. A template is at `./.env.example`.
- For production (Flux, K8s, CI), inject the same keys via your deploy
  platform's secret manager.

---

## 1. Where do values go?

| File | Scope | In git? |
|---|---|---|
| `./.env` | local `docker-compose up` | **NO** (gitignored) |
| `./.env.example` | template showing names + safe defaults | yes |
| `extra/application.yml` | legacy secret-bearing override (kept local) | **NO** — scrubbed from history |
| Platform secret manager | production | **NO** |

`docker-compose.yml` already reads `./.env` automatically and injects
variables into the right container via the `environment:` block.

---

## 2. Parent `.env` (used by multiple services)

These are the ones most people need to fill in. Everything else has a
sane default baked into the service's `application.yml`.

### Infrastructure

| Key | Default | Who reads it | Notes |
|---|---|---|---|
| `MYSQL_ROOT_PASSWORD` | `root` | `mysql` container | Docker-compose only |
| `MYSQL_DATABASE` | `confiance_users` | `mysql` container | Docker-compose only |
| `SPRING_DATASOURCE_USERNAME` | `root` | every Java service | |
| `SPRING_DATASOURCE_PASSWORD` | `root` | every Java service | Auth-service has a stricter default — override explicitly |
| `SPRING_REDIS_HOST` | `localhost` / `redis` | gateway, auth, user, notification, investment | |
| `SPRING_REDIS_PORT` | `6379` | same | |
| `SPRING_REDIS_PASSWORD` | _(empty)_ | same | |
| `EUREKA_CLIENT_SERVICEURL_DEFAULTZONE` | `http://localhost:8761/eureka/` | every client | Set to `http://discovery-service:8761/eureka/` inside docker |

### Auth / JWT (shared secret — every service validates the same token)

| Key | Default | Required | Notes |
|---|---|---|---|
| `JWT_SECRET` | `confianceSecretKeyForJWTTokenGenerationAndValidation2024` | **yes in prod** | Must match across every service |
| `JWT_EXPIRATION` | `86400000` (24 h) | no | ms |
| `JWT_REFRESH_EXPIRATION` | `604800000` (7 d) | no | ms |

### App URLs

| Key | Default | Who | Notes |
|---|---|---|---|
| `FRONTEND_URL` | `http://localhost:3000` | auth-service (password-reset links) | |

---

## 3. Per-service specific keys

### `auth-service` (port 8081)

Only consumes the shared `SPRING_DATASOURCE_*`, `SPRING_REDIS_*`, `JWT_*`,
`FRONTEND_URL`, and `EUREKA_*` from above.

Extra:
| Key | Default | Notes |
|---|---|---|
| `PASSWORD_RESET_EXPIRY_HOURS` | `24` | |

### `user-service` (port 8082)

Shared infra + JWT vars only.

### `notification-service` (port 8083)

The heavy one. All third-party provider keys live here because this
service owns email / SMS / file-upload / payments.

#### Email (SMTP — default provider)

| Key | Default | Notes |
|---|---|---|
| `MAIL_HOST` | `smtp.gmail.com` | |
| `MAIL_PORT` | `587` | |
| `MAIL_USERNAME` | _(placeholder)_ | **required** for real email sending |
| `MAIL_PASSWORD` | _(empty)_ | **required** — use an app-password, not the account password |
| `EMAIL_PROVIDER` | `smtp` | `smtp` \| `sendgrid` \| `aws-ses` |
| `EMAIL_FROM_ADDRESS` | `noreply@confiance.com` | |
| `EMAIL_FROM_NAME` | `Confiance Financial` | |

#### Email (SendGrid — alternative)

| Key | Default | Notes |
|---|---|---|
| `SENDGRID_API_KEY` | _(empty)_ | required only if `EMAIL_PROVIDER=sendgrid` |

#### Email (AWS SES — alternative)

| Key | Default | Notes |
|---|---|---|
| `AWS_SES_REGION` | `ap-south-1` | |
| `AWS_ACCESS_KEY` | _(empty)_ | required only if `EMAIL_PROVIDER=aws-ses` |
| `AWS_SECRET_KEY` | _(empty)_ | |

#### OTP / SMS (Twilio — default provider)

| Key | Default | Notes |
|---|---|---|
| `OTP_PROVIDER` | `twilio` | `twilio` \| `aws-sns` \| `msg91` |
| `TWILIO_ACCOUNT_SID` | _(empty)_ | starts with `AC…` |
| `TWILIO_AUTH_TOKEN` | _(empty)_ | **secret** |
| `TWILIO_PHONE_NUMBER` | _(empty)_ | E.164 e.g. `+19786256716` |
| `TWILIO_VERIFY_SERVICE_SID` | _(empty)_ | starts with `VA…` |

#### File upload (Cloudinary — optional)

When these are not set, files are written to a local volume
(`/app/uploads`) and served at `/api/v1/files/local/**`.

| Key | Default | Notes |
|---|---|---|
| `CLOUDINARY_CLOUD_NAME` | `dh187xay8` | your Cloudinary cloud name |
| `CLOUDINARY_API_KEY` | _(empty)_ | enables Cloudinary path |
| `CLOUDINARY_API_SECRET` | _(empty)_ | **secret** |
| `CLOUDINARY_FOLDER` | `confiance` | base folder for all uploads |

#### Payments (Razorpay)

| Key | Default | Notes |
|---|---|---|
| `RAZORPAY_KEY_ID` | _(empty)_ | starts with `rzp_test_…` or `rzp_live_…` |
| `RAZORPAY_KEY_SECRET` | _(empty)_ | **secret** |
| `RAZORPAY_WEBHOOK_SECRET` | _(empty)_ | **secret** — for webhook verification |
| `RAZORPAY_CURRENCY` | `INR` | |

#### Local file storage (fallback)

| Key | Default | Notes |
|---|---|---|
| `APP_UPLOAD_LOCAL_DIR` | `/app/uploads` | directory inside the container; backed by the `notification-uploads` named volume in `docker-compose.yml` |

### `investment-service` (port 8084)

Shared infra + JWT vars only.

### `transaction-service` (port 8085)

Shared infra + JWT vars only.

### `portfolio-service` (port 8086)

Shared infra + JWT vars only.

### `recommendation-service` (port 8087)

Shared infra + JWT vars only.

### `discovery-service` (port 8761), `config-service` (port 8888), `api-gateway` (port 8080)

No secrets. Only Eureka URL + standard infra vars.

---

## 4. Frontend (`confiance-platform/frontend`)

The frontend has its own `.env.production` (gitignored where secrets
would go). Only one value really matters:

| Key | Default | Notes |
|---|---|---|
| `VITE_API_BASE_URL` | `http://localhost:8080/api/v1` | baked into the bundle at `npm run build` time |
| `VITE_APP_NAME` | `Confiance Financial Platform` | |
| `VITE_APP_VERSION` | `1.0.0` | |
| `VITE_ENABLE_LOGS` | `false` | enables client-side debug logging |

To rebuild for a different backend:
```bash
VITE_API_BASE_URL=https://api.example.com/api/v1 docker compose up --build
```

---

## 5. Recommended `.env` template

Copy this to `./.env` and fill in the real secrets. `.env.example`
tracks this same shape.

```ini
# --- Infra ---
MYSQL_ROOT_PASSWORD=root
SPRING_DATASOURCE_USERNAME=root
SPRING_DATASOURCE_PASSWORD=root
SPRING_REDIS_PASSWORD=

# --- JWT (MUST be identical across every service) ---
JWT_SECRET=replace-me-with-a-long-random-string
JWT_EXPIRATION=86400000
JWT_REFRESH_EXPIRATION=604800000

# --- URLs ---
FRONTEND_URL=http://localhost:3000

# --- Email (notification-service) ---
MAIL_USERNAME=your-sender@example.com
MAIL_PASSWORD=your-app-password-here
EMAIL_FROM_ADDRESS=noreply@confiance.com
EMAIL_FROM_NAME=Confiance Financial

# --- SMS / OTP (Twilio) ---
TWILIO_ACCOUNT_SID=
TWILIO_AUTH_TOKEN=
TWILIO_PHONE_NUMBER=
TWILIO_VERIFY_SERVICE_SID=

# --- File storage (Cloudinary; empty => local fallback) ---
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=

# --- Payments (Razorpay) ---
RAZORPAY_KEY_ID=
RAZORPAY_KEY_SECRET=
RAZORPAY_WEBHOOK_SECRET=
```

---

## 6. Secret hygiene

- **Rotate any key that ever sat in git history**. Even after
  `git filter-branch` scrubbed `extra/application.yml`, any clone made
  before the rewrite still has the old values. If in doubt: rotate
  Twilio auth token, Razorpay secret + webhook, Cloudinary api-secret,
  SendGrid / AWS keys, and regenerate `JWT_SECRET`.
- `.gitignore` in the orchestration repo already covers `.env`,
  `*.env`, `extra/*` (except `.env.example`), `logs/`, `.claude/`,
  `*.bak`, `*.bak2`.
- GitHub push protection is enabled on this org — any committed secret
  pattern will be rejected at push time. Trust the pre-commit check,
  but don't rely on it: keep secrets out of source from the start.
