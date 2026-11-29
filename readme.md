# Claims checking  
Checking that claims are there require curl in container  


## check token claims  
az containerapp exec \
  --name my-ca \
  --resource-group my-rg


curl "$IDENTITY_ENDPOINT?api-version=2019-08-01&resource=https://graph.microsoft.com&client_id=$AZURE_CLIENT_ID" \
  -H "X-IDENTITY-HEADER: $IDENTITY_HEADER"

## add permissions  
POST /drives/{drive-id}/items/{folder-id}/permissions

{
  "roles": ["read"],
  "grantedToIdentities": [
    {
      "application": {
        "id": "<AZURE_CLIENT_ID>",
        "displayName": "<managed-identity-name>"
      }
    }
  ]
}

## Check perms

### check ps, to be continued  
$PSVersionTable
- if the version is not 7.x, install it  

winget install --id Microsoft.PowerShell --source winget

- then install modules  
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser -Repository PSGallery -Force  
Install-Module Microsoft.Graph.Applications -Scope CurrentUser -Repository PSGallery -Force

Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Applications

Connect-MgGraph -Scopes "User.Read" -UseDeviceCode -ContextScope Process  
Connect-MgGraph -Scopes "User.Read" -UseDeviceCode
Connect-MgGraph -Scopes "Application.Read.All","Directory.Read.All" -UseDeviceCode  

Get-MgContext | Select-Object Account,TenantId
Install-Module Microsoft.Graph.Identity.DirectoryManagement -Scope CurrentUser -Force