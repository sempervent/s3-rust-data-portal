# BlackLake Deployment Guide

This document records intended deployment instructions. Committed `blacklake-api` currently does not compile, so API image builds and stacks that start the committed API currently fail. These files are not a production deployment record. See [Project status](PROJECT_STATUS.md).

## Production Deployment

### Docker Compose

```bash
# Intended production deployment. Currently fails because committed `blacklake-api` does not compile.
docker-compose -f docker-compose.prod.yml up -d

# Intended custom configuration. Same current compile limitation.
BLACKLAKE_DOMAIN=blacklake.example.com docker-compose -f docker-compose.prod.yml up -d
```

### Kubernetes

```bash
# Intended Kubernetes apply. This is a deployment artifact, not evidence that the committed API currently builds.
kubectl apply -f k8s/

# Intended Helm install. Same current compile limitation for the API image.
helm install blacklake ./helm/blacklake -f helm/blacklake/values.yaml
```

## Additional Resources

- [Local Testing Guide](local_testing.md)
- [Fast Setup Guide](FAST_SETUP.md)
- [Migration Setup](MIGRATION_SETUP.md)
- [Project Status](PROJECT_STATUS.md)
- [Implementation Summary](IMPLEMENTATION_SUMMARY.md)

## Support

- **Documentation**: [Documentation Home](index.md)
- **Issues**: [GitHub Issues](https://github.com/sempervent/s3-rust-data-portal/issues)
- **Discussions**: GitHub Discussions are not enabled on this repository. Use [GitHub Issues](https://github.com/sempervent/s3-rust-data-portal/issues) instead.