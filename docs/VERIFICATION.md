# BlackLake Verification Guide

This document records intended verification procedures. Committed `blacklake-api` currently does not compile. The `curl` checks below are intended only when a working isolated stack is running. They are not current verification of a working committed stack. See [Project status](PROJECT_STATUS.md).

## System Verification Checklist

### ✅ **Infrastructure Components**

#### **Database (PostgreSQL)**
- [ ] Database connection established
- [ ] Migration scripts executed successfully
- [ ] Connection pooling configured
- [ ] Health checks responding
- [ ] Query performance optimized
- [ ] Backup procedures tested

#### **Storage (S3/MinIO)**
- [ ] S3 connection established
- [ ] Bucket creation and configuration
- [ ] Lifecycle policies applied
- [ ] Encryption enabled
- [ ] Presigned URL generation
- [ ] Health checks responding

#### **Search (Solr)**
- [ ] Solr connection established
- [ ] Document indexing working
- [ ] Search queries responding
- [ ] Suggestions working
- [ ] Reindexing functional
- [ ] Health checks responding

#### **Cache (Redis)**
- [ ] Redis connection established
- [ ] Cache operations working
- [ ] TTL configuration correct
- [ ] Statistics collection working
- [ ] Health checks responding

### ✅ **API Endpoints**

#### **Authentication**
- [ ] JWT token validation
- [ ] OIDC integration
- [ ] Rate limiting working
- [ ] Request timeouts configured
- [ ] Circuit breaker functional

#### **Repository Operations**
- [ ] Create repository
- [ ] List repositories
- [ ] Get repository details
- [ ] Update repository
- [ ] Delete repository

#### **File Operations**
- [ ] Upload files
- [ ] Download files
- [ ] List files
- [ ] Delete files
- [ ] File metadata extraction

#### **Search Operations**
- [ ] Text search
- [ ] Metadata search
- [ ] Filtered search
- [ ] Pagination
- [ ] Search suggestions

## Verification Procedures

### **1. System Health Checks**

These checks require a working isolated stack. Committed `blacklake-api` currently does not compile.

```bash
# Intended liveness check, only when a working isolated stack is running
curl http://localhost:8080/live

# Check database
curl http://localhost:8080/ready

# Check storage
curl http://localhost:8080/ready

# Check search
curl http://localhost:8080/ready

# Check cache
curl http://localhost:8080/ready
```

### **2. Authentication Verification**

```bash
# Get JWT token
TOKEN=$(curl -s -X POST http://localhost:8081/realms/blacklake/protocol/openid-connect/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=admin&password=admin&grant_type=password&client_id=blacklake" | jq -r .access_token)

# Test authenticated request
curl -H "Authorization: Bearer $TOKEN" http://localhost:8080/v1/repos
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