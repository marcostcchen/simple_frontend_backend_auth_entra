// Main Bicep template for Frontend-Backend Authentication POC
// This template creates all resources needed for the solution:
// - App Service Plans
// - Backend API App Service
// - Client Frontend App Service
// - Admin Frontend App Service
// - Easy Auth configuration

@description('Environment name (dev, staging, prod)')
param environment string = 'dev'

@description('Location for all resources')
param location string = resourceGroup().location

@description('Azure AD Tenant ID for authentication')
param tenantId string

@description('Azure AD App Registration Client ID')
param appRegistrationClientId string

@description('Azure AD App Registration Client Secret')
@secure()
// Note: This parameter is used by the deployment workflow to configure the secret post-deployment
// It's not directly used in the template to avoid storing secrets in the deployment
#disable-next-line no-unused-params
param appRegistrationClientSecret string

@description('Authorized Group ID for backend authorization')
param authorizedGroupId string

@description('Backend API URL (will be set after backend deployment)')
param backendApiUrl string = ''

@description('Unique suffix for resource names')
param uniqueSuffix string = uniqueString(resourceGroup().id)

// Variables
var appServicePlanName = 'asp-auth-poc-${environment}-${uniqueSuffix}'
var backendAppName = 'api-auth-poc-${environment}-${uniqueSuffix}'
var clientFrontendAppName = 'client-auth-poc-${environment}-${uniqueSuffix}'
var adminFrontendAppName = 'admin-auth-poc-${environment}-${uniqueSuffix}'

// Tags
var commonTags = {
  Environment: environment
  Project: 'Frontend-Backend-Auth-POC'
  ManagedBy: 'Bicep'
}

// App Service Plan (Linux)
resource appServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: appServicePlanName
  location: location
  tags: commonTags
  sku: {
    name: 'B1'
    tier: 'Basic'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    reserved: true // Required for Linux plans
  }
}

// Backend API App Service (Python/FastAPI)
resource backendApp 'Microsoft.Web/sites@2023-01-01' = {
  name: backendAppName
  location: location
  tags: commonTags
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'PYTHON|3.11'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: [
        {
          name: 'SCM_DO_BUILD_DURING_DEPLOYMENT'
          value: 'true'
        }
        {
          name: 'ENVIRONMENT'
          value: environment
        }
        {
          name: 'TENANT_ID'
          value: tenantId
        }
        {
          name: 'FRONTEND_APP_ID'
          value: appRegistrationClientId
        }
        {
          name: 'AUTHORIZED_GROUP_ID'
          value: authorizedGroupId
        }
        {
          name: 'CORS_ORIGINS'
          value: 'https://${clientFrontendAppName}.azurewebsites.net,https://${adminFrontendAppName}.azurewebsites.net'
        }
      ]
      appCommandLine: 'uvicorn main:app --host 0.0.0.0 --port 8000'
    }
  }
}

// Backend Easy Auth Configuration
resource backendAuthSettings 'Microsoft.Web/sites/config@2023-01-01' = {
  parent: backendApp
  name: 'authsettingsV2'
  properties: {
    globalValidation: {
      requireAuthentication: false // Public health endpoint needs no auth
      unauthenticatedClientAction: 'Return401'
    }
    identityProviders: {
      azureActiveDirectory: {
        enabled: true
        registration: {
          openIdIssuer: 'https://sts.windows.net/${tenantId}/v2.0'
          clientId: appRegistrationClientId
          clientSecretSettingName: 'MICROSOFT_PROVIDER_AUTHENTICATION_SECRET'
        }
        validation: {
          allowedAudiences: [
            'api://${appRegistrationClientId}'
            appRegistrationClientId
          ]
        }
      }
    }
    login: {
      tokenStore: {
        enabled: true
      }
    }
  }
}

// Client Frontend App Service (React/Node.js)
resource clientFrontendApp 'Microsoft.Web/sites@2023-01-01' = {
  name: clientFrontendAppName
  location: location
  tags: commonTags
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|20-lts'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: [
        {
          name: 'REACT_APP_API_URL'
          value: !empty(backendApiUrl) ? backendApiUrl : 'https://${backendAppName}.azurewebsites.net'
        }
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: '20-lts'
        }
      ]
      appCommandLine: 'node server.js'
    }
  }
}

// Client Frontend Easy Auth Configuration
resource clientAuthSettings 'Microsoft.Web/sites/config@2023-01-01' = {
  parent: clientFrontendApp
  name: 'authsettingsV2'
  properties: {
    globalValidation: {
      requireAuthentication: true
      unauthenticatedClientAction: 'RedirectToLoginPage'
      redirectToProvider: 'azureActiveDirectory'
    }
    identityProviders: {
      azureActiveDirectory: {
        enabled: true
        registration: {
          openIdIssuer: 'https://sts.windows.net/${tenantId}/v2.0'
          clientId: appRegistrationClientId
          clientSecretSettingName: 'MICROSOFT_PROVIDER_AUTHENTICATION_SECRET'
        }
        login: {
          loginParameters: [
            'scope=openid profile email'
          ]
        }
      }
    }
    login: {
      tokenStore: {
        enabled: true
      }
    }
  }
}

// Admin Frontend App Service (React/Node.js)
resource adminFrontendApp 'Microsoft.Web/sites@2023-01-01' = {
  name: adminFrontendAppName
  location: location
  tags: commonTags
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|20-lts'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: [
        {
          name: 'REACT_APP_API_URL'
          value: !empty(backendApiUrl) ? backendApiUrl : 'https://${backendAppName}.azurewebsites.net'
        }
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: '20-lts'
        }
      ]
      appCommandLine: 'node server.js'
    }
  }
}

// Admin Frontend Easy Auth Configuration
resource adminAuthSettings 'Microsoft.Web/sites/config@2023-01-01' = {
  parent: adminFrontendApp
  name: 'authsettingsV2'
  properties: {
    globalValidation: {
      requireAuthentication: true
      unauthenticatedClientAction: 'RedirectToLoginPage'
      redirectToProvider: 'azureActiveDirectory'
    }
    identityProviders: {
      azureActiveDirectory: {
        enabled: true
        registration: {
          openIdIssuer: 'https://sts.windows.net/${tenantId}/v2.0'
          clientId: appRegistrationClientId
          clientSecretSettingName: 'MICROSOFT_PROVIDER_AUTHENTICATION_SECRET'
        }
        login: {
          loginParameters: [
            'scope=openid profile email'
          ]
        }
      }
    }
    login: {
      tokenStore: {
        enabled: true
      }
    }
  }
}

// Outputs
output backendAppName string = backendApp.name
output backendUrl string = 'https://${backendApp.properties.defaultHostName}'
output clientFrontendAppName string = clientFrontendApp.name
output clientFrontendUrl string = 'https://${clientFrontendApp.properties.defaultHostName}'
output adminFrontendAppName string = adminFrontendApp.name
output adminFrontendUrl string = 'https://${adminFrontendApp.properties.defaultHostName}'
output appServicePlanName string = appServicePlan.name
