# altcoin-deploy

Docker Compose deployment layer for altcoin / altcoin-admin.

This repo contains only deployment assets (no trading source code):

- `deploy/container/*` - compose stack, Dockerfile, entrypoints, install wizard
- `docs/container_install_wizard_zh.md` - install/update/migration guide

## Quick Start

```bash
bash deploy/container/install-wizard.sh
```

## Notes

- Keep your existing `altcoin` and `altcoin-admin` repos unchanged.
- This repo expects both code repos to exist on the target server and will ask for their paths.
- Secrets are generated into `deploy/container/compose.env` and backend runtime `.env.local`.
