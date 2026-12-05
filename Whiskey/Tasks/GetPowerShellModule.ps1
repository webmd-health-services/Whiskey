function Get-WhiskeyPowerShellModule
{
    [CmdletBinding()]
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'GetPowerShellModule')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsInitialize', $true)]
    param(
        [Parameter(Mandatory)]
        [Whiskey.Context]$TaskContext,

        [String]$Name,

        [String]$Version,

        [switch]$AllowPrerelease,

        [Whiskey.Tasks.ValidatePath(AllowNonexistent,Create,PathType='Directory')]
        [String]$Path,

        [switch]$Import
    )

    Set-StrictMode -Version 'Latest'
    Use-CallerPreference -Cmdlet $PSCmdlet -SessionState $ExecutionContext.SessionState

    if( -not $Name )
    {
        Stop-WhiskeyTask -TaskContext $TaskContext -Message 'Property "Name" is mandatory. It should be set to the name of the PowerShell module you want installed.'
        return
    }

    if( $TaskContext.ShouldClean )
    {
        Uninstall-WhiskeyPowerShellModule -Name $Name -PSModulesParentDirPath $TaskContext.BuildRoot -Path $Path
        return
    }

    if( -not $Path )
    {
        $Path = Get-WhiskeyPSModulePath -PSModulesParentDirPath $TaskContext.BuildRoot -Create
        $Path = $Path | Resolve-Path -Relative
    }

    $module = Find-WhiskeyPowerShellModule -Name $Name `
                                           -Version $Version `
                                           -PSModulesParentDirPath $TaskContext.BuildRoot `
                                           -AllowPrerelease:$AllowPrerelease `
                                           -ErrorAction Stop
    if( -not $module )
    {
        return
    }

    # PackageManagement/PowerShellGet functions don't like relative paths.
    $fullPath = $Path | Resolve-Path | Select-Object -ExpandProperty 'ProviderPath'

    Write-WhiskeyInfo -Context $TaskContext -Message ('Installing PowerShell module {0} {1} to {2}.' -f $Name,$module.Version,$Path)
    $moduleRoot = Install-WhiskeyPowerShellModule -Name $Name `
                                                  -Version $module.Version `
                                                  -PSModulesParentDirPath $TaskContext.BuildRoot `
                                                  -SkipImport:(-not $Import) `
                                                  -AllowPrerelease:$AllowPrerelease `
                                                  -Path $fullPath `
                                                  -ErrorAction Stop
    Write-WhiskeyVerbose -Context $TaskContext -Message ('  {0}' -f $moduleRoot)
}