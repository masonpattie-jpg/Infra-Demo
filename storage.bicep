// Infra-Demo Azure sample (goes on the main branch as azure/storage.bicep).
//
// Demo material only. Never deploy this.
// The storage account carries known misconfigurations on purpose:
// public blob access, plain HTTP allowed, and an old TLS version.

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
