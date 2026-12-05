
function Set-WhiskeyTaskDefaults
{
    [CmdletBinding()]
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'TaskDefaults')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsInitialize', $true)]
    param(
        [Parameter(Mandatory)]
        [Whiskey.Context]$TaskContext,

        [Parameter(Mandatory)]
        [hashtable]$TaskParameter
    )

    Set-StrictMode -Version 'Latest'
    Use-CallerPreference -Cmdlet $PSCmdlet -SessionState $ExecutionContext.SessionState

    foreach ($taskName in $TaskParameter.Keys)
    {
        foreach ($propertyName in $TaskParameter[$taskName].Keys)
        {
            Add-WhiskeyTaskDefault -Context $TaskContext -TaskName $taskName -PropertyName $propertyname -Value $TaskParameter[$taskName][$propertyName] -Force
        }
    }
}
