

param location string = resourceGroup().location

resource reportArchive 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: 'acmereportarchive'
  location: location
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    allowBlobPublicAccess: true
    supportsHttpsTrafficOnly: false
    minimumTlsVersion: 'TLS1_0'
  }
}
