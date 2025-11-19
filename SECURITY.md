# Security Policy

## Security Features

This project implements several security best practices:

### Authentication & Authorization
- **Azure AD Integration**: Authentication handled by Microsoft Entra ID (Azure AD)
- **Easy Auth**: Platform-level authentication on Azure App Service
- **JWT Token Validation**: Backend validates all tokens using Azure AD public keys
- **Group-Based Authorization**: Access control using Azure AD security groups

### Network Security
- **HTTPS Only**: All production deployments enforce HTTPS
- **CORS Configuration**: Strict CORS policy allowing only configured origins
- **Rate Limiting**: Express rate limiter prevents DoS attacks (100 req/15min per IP)

### Secrets Management
- **Environment Variables**: Sensitive values stored in environment variables
- **No Hardcoded Secrets**: Client secrets configured via deployment workflows
- **Key Vault Support**: Optional Azure Key Vault integration for production

### Code Security
- **CodeQL Analysis**: Automated security scanning with GitHub Actions
- **Dependency Scanning**: Automated vulnerability checks on dependencies
- **Minimal Dependencies**: Only essential packages included

## Supported Versions

| Component | Version | Supported |
|-----------|---------|-----------|
| Backend (FastAPI) | Latest | ✅ |
| Client Frontend | Latest | ✅ |
| Admin Frontend | Latest | ✅ |

## Reporting a Vulnerability

If you discover a security vulnerability, please report it by:

1. **DO NOT** create a public GitHub issue
2. Email the repository maintainers directly (check GitHub profile)
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

We will respond within 48 hours and provide updates as we investigate and address the issue.

## Security Best Practices for Deployment

### Azure Configuration
- Enable Easy Auth on all App Services
- Use managed identities where possible
- Store secrets in Azure Key Vault
- Enable Application Insights for monitoring
- Configure Azure AD conditional access policies

### Application Settings
- Set `HTTPS_ONLY` to true
- Use strong client secrets (rotate regularly)
- Limit CORS origins to known domains
- Enable diagnostic logging

### Network Configuration
- Use Azure Private Link for enhanced isolation (optional)
- Configure Application Gateway with WAF for additional protection (optional)
- Set up DDoS protection (standard tier recommended for production)

### Monitoring
- Enable Azure Monitor alerts for suspicious activity
- Review Azure AD sign-in logs regularly
- Monitor rate limit hits
- Set up alerts for authentication failures

## Known Limitations

This is a Proof of Concept project. For production use, consider:
- Adding Web Application Firewall (WAF)
- Implementing additional input validation
- Adding comprehensive logging and monitoring
- Setting up automated security testing in CI/CD
- Implementing certificate pinning for mobile apps (if applicable)
- Adding Content Security Policy (CSP) headers

## Security Updates

Security updates are released as needed. Monitor:
- GitHub Security Advisories for this repository
- Dependency vulnerability alerts
- Azure security bulletins for App Service and Azure AD
