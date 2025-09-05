# Authenticate to Azure
Connect-AzAccount

# Variables (replace with actual values)
$subscriptionId = "<your-subscription-id>"
$resourceGroup = "<your-resource-group>"
$entraAppId = "<entra-app-id>"
$dceName = "<data-collection-endpoint-name>"
$dcrName = "<data-collection-rule-name>"
$logAnalyticsWorkspace = "<log-analytics-workspace-name>"
$logAnalyticsTable = "<custom-table-name>"

# Set subscription context
Set-AzContext -SubscriptionId $subscriptionId

# 1. Delete Entra Application
Write-Host "Deleting Entra Application..."
Remove-AzADApplication -ApplicationId $entraAppId -Force

# 2. Delete Role Assignments for the Entra App
Write-Host "Removing Role Assignments..."
$assignments = Get-AzRoleAssignment | Where-Object { $_.PrincipalId -eq $entraAppId }
foreach ($assignment in $assignments) {
    Remove-AzRoleAssignment -RoleDefinitionId $assignment.RoleDefinitionId -Scope $assignment.Scope -ObjectId $assignment.ObjectId -Force
}

# 3. Delete Data Collection Endpoint (DCE)
Write-Host "Deleting Data Collection Endpoint..."
Remove-AzDataCollectionEndpoint -ResourceGroupName $resourceGroup -Name $dceName -Force

# 4. Delete Data Collection Rule (DCR)
Write-Host "Deleting Data Collection Rule..."
Remove-AzDataCollectionRule -ResourceGroupName $resourceGroup -Name $dcrName -Force

# 5. Delete Log Analytics Table
Write-Host "Deleting Log Analytics Table..."
$workspace = Get-AzOperationalInsightsWorkspace -ResourceGroupName $resourceGroup -Name $logAnalyticsWorkspace
Remove-AzOperationalInsightsCustomLog -ResourceGroupName $resourceGroup -WorkspaceName $workspace.Name -Name $logAnalyticsTable -Force

Write-Host "Cleanup complete."
