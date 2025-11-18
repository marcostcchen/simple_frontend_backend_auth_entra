# Azure AD Authorization Setup Guide

This guide provides detailed step-by-step instructions for configuring Azure AD authentication and group-based authorization for this application.

## Prerequisites

- Azure subscription with permissions to create resources
- Azure AD tenant access with permissions to:
  - Create App Registrations
  - Create Security Groups
  - Assign users to groups
- Two Azure App Services (Frontend and Backend) deployed

## Overview

This setup enables:
- **Authentication**: Verify users via Azure AD
- **Authorization**: Control access based on Azure AD security group membership
- **Token Flow**: ID tokens from Easy Auth validated by backend

## Step 1: Create Azure AD Security Group

### 1.1 Navigate to Azure AD

1. Go to [Azure Portal](https://portal.azure.com)
2. Search for "Azure Active Directory" or "Microsoft Entra ID"
3. Click on your directory

### 1.2 Create Security Group

1. In the left menu, click **Groups**
2. Click **+ New group**
3. Configure:
   - **Group type**: Security
   - **Group name**: `App-Authorized-Users` (or your preferred name)
   - **Group description**: "Users authorized to access the application"
   - **Membership type**: Assigned (or Dynamic if you want rules-based membership)
4. Click **Create**

### 1.3 Get Group Object ID

1. Click on the newly created group
2. In the Overview tab, find **Object ID**
3. **Copy this GUID** - you'll need it for backend configuration
4. Example: `c973b094-183b-4013-9403-916ade678d9d`

### 1.4 Add Members to Group

1. In the group details, click **Members** in the left menu
2. Click **+ Add members**
3. Search for and select users who should have access
4. Click **Select**

**Important**: Users must be added to this group to access protected endpoints.

## Step 2: Create App Registration

### 2.1 Register Application

1. In Azure AD, go to **App registrations**
2. Click **+ New registration**
3. Configure:
   - **Name**: `frontend-app` (or your preferred name)
   - **Supported account types**: 
     - Single tenant (your organization only) - Recommended
     - Or multi-tenant if needed
   - **Redirect URI**: 
     - Platform: Web
     - URI: `https://your-frontend-app.azurewebsites.net/.auth/login/aad/callback`
4. Click **Register**

### 2.2 Get Application (Client) ID

1. In the app registration Overview page
2. Copy the **Application (client) ID**
3. Example: `a1462e68-ad54-4732-8eb2-7c29d0099e17`
4. Save this - you'll need it for backend configuration as `FRONTEND_APP_ID`

### 2.3 Get Tenant ID

1. In the app registration Overview page
2. Copy the **Directory (tenant) ID**
3. Example: `260f0382-6991-491a-83b7-88391c915182`
4. Save this - you'll need it for backend configuration as `TENANT_ID`

## Step 3: Configure Token Claims

### 3.1 Add Groups Claim to ID Token

1. In your app registration, go to **Token configuration** (left menu)
2. Click **+ Add groups claim**
3. Select:
   - ✅ **Security groups**
   - Token type: **ID** (very important!)
   - Group ID type: **Group ID** (not sAMAccountName)
4. Click **Add**

### 3.2 Verify Token Configuration

1. In Token configuration, you should see:
   - **groups** - Security groups - ID
2. This ensures group IDs are included in ID tokens sent to your app

**Important**: Without this configuration, group-based authorization won't work.

## Step 4: Configure Frontend App Service Easy Auth

### 4.1 Enable Authentication

1. Go to your **Frontend App Service** in Azure Portal
2. In the left menu, click **Authentication**
3. Click **Add identity provider**

### 4.2 Configure Microsoft Provider

1. **Identity provider**: Microsoft
2. **App registration type**: Pick an existing app registration in this directory
3. **Name or app ID**: Select or paste your app registration client ID
4. **Issuer URL**: Leave default (or specify if needed)
5. **Allowed token audiences**: Leave default
6. **Client secret**: Create new secret if prompted (for web apps)
   - Go to app registration → Certificates & secrets → New client secret
   - Copy the secret value (not ID)
   - Paste in Easy Auth configuration

### 4.3 Authentication Settings

1. **Restrict access**: Require authentication
2. **Unauthenticated requests**: HTTP 302 Found redirect (recommended for web apps)
3. **Token store**: ✅ Enabled (required for `/.auth/me` endpoint)
4. **Allowed external redirect URLs**: Add if needed

### 4.4 Advanced Settings (Optional)

1. Click **Next: Permissions** if you need additional API permissions
2. Review and click **Add**

### 4.5 Verify Frontend Easy Auth

1. Visit your frontend URL: `https://your-frontend-app.azurewebsites.net`
2. You should be redirected to Azure AD login
3. After login, you should see your app
4. Test the `/.auth/me` endpoint:
   ```bash
   curl https://your-frontend-app.azurewebsites.net/.auth/me
   ```
5. Should return JSON with your authentication info including `id_token`

## Step 5: Configure Backend App Service

### 5.1 Set Environment Variables

1. Go to your **Backend App Service** in Azure Portal
2. Click **Configuration** (left menu, under Settings)
3. Click **+ New application setting** for each variable:

**Required Settings:**

| Name | Value | Example |
|------|-------|---------|
| `TENANT_ID` | Your Azure AD tenant ID | `260f0382-6991-491a-83b7-88391c915182` |
| `FRONTEND_APP_ID` | Your app registration client ID | `a1462e68-ad54-4732-8eb2-7c29d0099e17` |
| `AUTHORIZED_GROUP_ID` | Security group object ID | `c973b094-183b-4013-9403-916ade678d9d` |
| `ENVIRONMENT` | `production` | `production` |
| `CORS_ORIGINS` | Frontend URL (comma-separated) | `https://your-frontend-app.azurewebsites.net` |
| `HOST` | `0.0.0.0` | `0.0.0.0` |
| `PORT` | `8000` | `8000` |

4. Click **Save** after adding all settings
5. The app will restart automatically

### 5.2 Configure Startup Command

1. In the same **Configuration** page
2. Go to **General settings** tab
3. **Startup Command**: `uvicorn main:app --host 0.0.0.0 --port 8000`
4. Click **Save**

### 5.3 Enable Backend Easy Auth (Optional)

The backend doesn't need Easy Auth enabled because it validates tokens programmatically. However, if you want double protection:

1. Go to **Authentication** in backend App Service
2. Add identity provider: Microsoft
3. Use the same app registration
4. **Restrict access**: Allow unauthenticated requests (backend handles auth in code)
5. **Token store**: Disabled (not needed for backend)

**Note**: This is optional. The backend validates tokens using JWT validation, not Easy Auth headers.

## Step 6: Configure CORS

### 6.1 Backend CORS (Already configured in code)

The backend `main.py` already configures CORS using the `CORS_ORIGINS` environment variable:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.get_cors_origins(),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

Ensure `CORS_ORIGINS` includes your frontend URL.

### 6.2 Verify CORS in Azure Portal (Optional)

1. Go to backend App Service
2. Click **CORS** (left menu, under API)
3. Add frontend URL: `https://your-frontend-app.azurewebsites.net`
4. ✅ Enable **Enable Access-Control-Allow-Credentials**
5. Click **Save**

**Note**: Code-based CORS (in FastAPI) takes precedence over portal settings.

## Step 7: Test the Configuration

### 7.1 Test Authentication

1. Visit frontend: `https://your-frontend-app.azurewebsites.net`
2. Should redirect to Azure AD login
3. Login with a test user account
4. Should redirect back to the app

### 7.2 Test Public Endpoint

Click "Check Backend Health" button - should return:
```json
{
  "status": "healthy",
  "message": "Backend API is running"
}
```

### 7.3 Test Authenticated Endpoint

Click "Get User Info" button - should return:
```json
{
  "authenticated": true,
  "user": {
    "name": "John Doe",
    "user_id": "...",
    "email": "john.doe@company.com",
    "username": "john.doe@company.com",
    "roles": [],
    "groups": ["c973b094-...", "other-group-id-..."]
  },
  "token_info": {
    "issued_at": "2024-01-01T12:00:00Z",
    "expires_at": "2024-01-01T13:00:00Z",
    "audience": "a1462e68-ad54-4732-8eb2-7c29d0099e17"
  }
}
```

### 7.4 Test Group Authorization Debug

Click "Get My Groups" button - should show:
```json
{
  "user": "john.doe@company.com",
  "groups": ["c973b094-183b-4013-9403-916ade678d9d", "..."],
  "authorized_group_id": "c973b094-183b-4013-9403-916ade678d9d",
  "is_authorized": true
}
```

**Check**:
- ✅ `is_authorized: true` means user is in the group
- ❌ `is_authorized: false` means user is NOT in the group

### 7.5 Test Protected Endpoint

Click "Call Test API" button:

**If user is in authorized group**:
```json
{
  "message": "Backend is working!",
  "timestamp": "2024-01-01T12:00:00.123456",
  "authenticated": true,
  "authorized": true
}
```

**If user is NOT in authorized group**:
```
Error: HTTP error! status: 403 - {"detail":"Forbidden: User is not a member of the required group"}
```

## Step 8: Troubleshooting

### Issue: Token Validation Fails

**Symptoms**: 401 Unauthorized when calling authenticated endpoints

**Solutions**:
1. Verify `TENANT_ID` matches your Azure AD tenant
2. Verify `FRONTEND_APP_ID` matches app registration client ID
3. Check token hasn't expired (tokens expire after 1 hour by default)
4. Verify Easy Auth is enabled on frontend
5. Check backend logs: `az webapp log tail --name <backend-app-name> --resource-group <rg-name>`

### Issue: Groups Not in Token

**Symptoms**: `/api/groups` returns empty array, authorization always fails

**Solutions**:
1. Verify "groups" claim is added in Token configuration (Step 3.1)
2. Ensure claim type is **ID token** (not access token)
3. Re-login to get new token with groups claim
4. Check user is actually a member of the security group
5. Test token contents:
   - Get token from `/.auth/me`
   - Decode at [jwt.io](https://jwt.io)
   - Check if `groups` claim exists

### Issue: Authorization Fails (403)

**Symptoms**: User authenticated but `/api/test` returns 403

**Solutions**:
1. Verify user is member of security group in Azure AD
2. Confirm `AUTHORIZED_GROUP_ID` matches group Object ID exactly
3. Use `/api/groups` to see actual groups in token
4. Check for typos in environment variables
5. Restart backend App Service after changing environment variables

### Issue: CORS Errors

**Symptoms**: Browser console shows CORS errors

**Solutions**:
1. Add frontend URL to `CORS_ORIGINS` environment variable
2. Include protocol in URL: `https://...` not just domain
3. Don't include trailing slash in CORS origin
4. Restart backend after changing CORS settings
5. Check browser developer tools Network tab for preflight (OPTIONS) requests

### Issue: Easy Auth Not Working

**Symptoms**: No login redirect, `/.auth/me` returns 401

**Solutions**:
1. Verify Authentication is enabled in App Service
2. Check identity provider is configured correctly
3. Verify app registration exists and client ID is correct
4. Ensure token store is enabled in Easy Auth settings
5. Check redirect URI matches in app registration: `https://<app>.azurewebsites.net/.auth/login/aad/callback`

### Issue: Backend Doesn't Start

**Symptoms**: App Service shows "Application Error"

**Solutions**:
1. Check startup command: `uvicorn main:app --host 0.0.0.0 --port 8000`
2. Verify all required environment variables are set
3. Check Application Insights for errors
4. View log stream: App Service → Monitoring → Log stream
5. Verify Python runtime is set to 3.11
6. Check if `main.py` exists in deployment

## Step 9: Monitoring and Logging

### Enable Application Insights

1. Go to your App Service
2. Click **Application Insights** (left menu)
3. Click **Turn on Application Insights**
4. Create new or select existing instance
5. Click **Apply**

### View Logs

**Real-time logs**:
```bash
az webapp log tail --name <app-name> --resource-group <rg-name>
```

**Download logs**:
```bash
az webapp log download --name <app-name> --resource-group <rg-name>
```

**Portal**: App Service → Monitoring → Log stream

### Monitor Authentication

1. Go to Azure AD → Sign-in logs
2. Filter by application name
3. View successful and failed sign-ins
4. Check for errors or issues

## Security Best Practices

1. ✅ **Use HTTPS** in production (enabled by default in Azure)
2. ✅ **Enable token store** on frontend Easy Auth
3. ✅ **Validate tokens server-side** (already implemented)
4. ✅ **Check group membership** for sensitive operations
5. ✅ **Use security groups** for authorization (not individual users)
6. ✅ **Monitor sign-in logs** for suspicious activity
7. ✅ **Rotate secrets** regularly (client secrets)
8. ✅ **Use managed identities** where possible
9. ✅ **Enable Application Insights** for monitoring
10. ✅ **Set token expiration** appropriately (default: 1 hour)

## Additional Configuration

### Custom Token Expiration

1. Go to App Registration → Token configuration
2. Click **+ Add optional claim**
3. Configure token lifetime as needed

### Multi-Factor Authentication

1. Go to Azure AD → Security → Conditional Access
2. Create new policy requiring MFA for the application

### Dynamic Group Membership

1. Change security group to Dynamic membership type
2. Create rules based on user attributes
3. Example: All users in Marketing department

### Multiple Authorization Groups

Update backend code to check multiple groups:

```python
# app/config.py
admin_group_id: str = Field(default="", env="ADMIN_GROUP_ID")
user_group_id: str = Field(default="", env="USER_GROUP_ID")

# app/security/dependencies.py
async def require_admin_group(claims: dict = Depends(get_token_claims)):
    if not validator.is_member_of_group(claims, settings.admin_group_id):
        raise HTTPException(status_code=403, detail="Admin access required")
    return claims
```

## Summary Checklist

- [ ] Created Azure AD security group
- [ ] Copied group Object ID
- [ ] Added users to security group
- [ ] Created app registration
- [ ] Copied application (client) ID
- [ ] Copied tenant ID
- [ ] Added groups claim to ID token
- [ ] Configured frontend Easy Auth
- [ ] Verified `/.auth/me` works
- [ ] Set backend environment variables
- [ ] Configured backend startup command
- [ ] Configured CORS
- [ ] Tested public endpoint (health)
- [ ] Tested authenticated endpoint (userinfo)
- [ ] Tested authorization debug (groups)
- [ ] Tested protected endpoint (test)
- [ ] Enabled Application Insights
- [ ] Verified authorization works correctly

## Next Steps

1. Test with multiple users (in group and not in group)
2. Monitor authentication logs in Azure AD
3. Set up alerts for authentication failures
4. Document internal procedures for adding users
5. Consider additional security measures for production

---

**For more information, see:**
- Main project documentation: `README.md`
- Detailed architecture: `.github/copilot-instructions.md`
- Frontend setup: `frontend/README.md`
