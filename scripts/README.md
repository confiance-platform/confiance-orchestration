# Automation Scripts

Essential scripts for development and deployment.

---

## Available Scripts

### `build-common-lib.sh`
Build and install common-lib to local Maven repository.

```bash
./scripts/build-common-lib.sh
```

### `clean-build.sh`
Clean rebuild all services.

```bash
./scripts/clean-build.sh
```

### `push-all-repos.sh`
Commit and push all services to GitHub.

```bash
./scripts/push-all-repos.sh
```

### `push-dockerfiles.sh`
Update Dockerfiles in all services.

```bash
./scripts/push-dockerfiles.sh
```

### `push-security-fixes.sh`
Deploy security fixes to all services.

```bash
./scripts/push-security-fixes.sh
```

### `git-setup.sh`
Initialize Git repositories (one-time setup).

```bash
./scripts/git-setup.sh
```

---

## Usage

Most common workflow:

```bash
# Make changes to code
# ...

# Clean rebuild
./scripts/clean-build.sh

# Test locally
cd flux
docker-compose -f docker-compose-local.yml up -d --build

# Push to GitHub (triggers CI/CD)
./scripts/push-all-repos.sh
```

---

**For detailed project information, see:** `../PROJECT.md`