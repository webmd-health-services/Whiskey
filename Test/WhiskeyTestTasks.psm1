# A collection of tasks to use in tests.

$lastTaskBoundParameters = $null

function AliasedTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Aliases', ('OldAliasedTaskName','AnotherOldAliasedTaskName'))]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function AlternateStandardParameterNamesTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        $Context,
        $Parameter
    )
    $script:lastTaskBoundParameters = $PSBoundParameters
}

function BuildOnlyTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function CapturesCommonPreferencesTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding(SupportsShouldProcess)]
    param(
    )

    Use-CallerPreference -Cmdlet $PSCmdlet -SessionState $ExecutionContext.SessionState

    $script:lastTaskBoundParameters = $PSBoundParameters
    foreach( $prefName in @( 'VerbosePreference', 'WhatIfPreference', 'DebugPreference', 'InformationPreference', 'ErrorActionPreference' ) )
    {
        $lastTaskBoundParameters[$prefName] = Get-Variable -Name $prefName -ValueOnly
    }
}

function Clear-LastTaskBoundParameter
{
    $script:lastTaskBoundParameters = $null
}

function DefaultParameterNameTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:DefaultParameterName', 'TheDefaultParam')]
    param(
        [String] $TheDefaultParam
    )
}

function DuplicateAliasTask1
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Aliases', 'DuplicateAliasTask')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:WarnWhenUsingAlias', $true)]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function DuplicateAliasTask2
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Aliases', 'DuplicateAliasTask')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:WarnWhenUsingAlias', $true)]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function DuplicateTask1
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'DuplicateTask')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function DuplicateTask2
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'DuplicateTask')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function FailingTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter,
        $Message = 'Failed!'
    )

    Stop-WhiskeyTask -TaskContext $TaskContext -Message $Message
}

function Get-LastTaskBoundParameter
{
    return $lastTaskBoundParameters
}

function LinuxOnlyTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Platform', 'Linux')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function MacOSOnlyTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Platform', 'MacOS')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function NamedParametersTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    [CmdletBinding()]
    param(
        [String]$Yolo,
        [String]$Fubar,
        [switch]$SwitchOne,
        [switch]$SwitchTwo,
        [switch]$SwitchThree,
        [bool]$Bool,
        [int]$Int,
        [bool]$NoBool,
        [int]$NoInt
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function NoOpTask
{
    [CmdletBinding()]
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ObsoleteAliasTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Aliases', 'OldObsoleteAliasTaskName')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:WarnWhenUsingAlias', $true)]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function ObsoleteTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [Obsolete()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function ObsoleteWithCustomMessageTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [Obsolete('Use the NonObsoleteTask instead.')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function ParameterValueFromVariableTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ParameterValueFromVariable('WHISKEY_ENVIRONMENT')]
        [String]$Environment
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ParameterValueFromVariablePropertyTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ParameterValueFromVariable('WHISKEY_ENVIRONMENT.Length')]
        [String]$Environment
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function RequiresNodeTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    [Whiskey.RequiresTool('Node',PathParameterName='NodePath')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function RequiresNodeFailingTask
{
    <#
    .SYNOPSIS
    A task that requires a tool to be intalled (Node) but fails when run. Use this to test that tools get installed even
    if a task doesn't run (i.e. during Clean and Initialize modes).
    #>
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    [Whiskey.RequiresTool('Node',PathParameterName='NodePath')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )

    Stop-WhiskeyTask 'Failed!'
}

function SupportsCleanAndInitializeTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsInitialize', $true)]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function SupportsCleanTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsClean', $true)]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function SupportsInitializeTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:SupportsInitialize', $true)]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function ValidateMandatoryDirectoryTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory,PathType='Directory')]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateMandatoryFilesTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory,PathType='File')]
        [String[]]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateMandatoryFileTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory,PathType='File')]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateOptionalFileTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(PathType='File')]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateMandatoryNonexistentFileTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory,PathType='File',AllowNonexistent)]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateMandatoryNonexistentFilesTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory,PathType='File',AllowNonexistent)]
        [String[]]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateMandatoryPathTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory)]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateOptionalNonexistentPathTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath(AllowNonexistent)]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateOptionalPathsTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath()]
        [String[]]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateOptionalPathTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [Whiskey.Tasks.ValidatePath()]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function WindowsOnlyTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Platform', 'Windows')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function WindowsAndLinuxTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Platform', 'Windows,Linux')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )
}

function WrapsNoOpTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter
    )

    Invoke-WhiskeyTask -TaskContext $TaskContext -Parameter $TaskParameter -Name 'NoOpTask'
}

function SetStrictModeViolationTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
    )

    Set-StrictMode -Version 'Latest'
    $ErrorActionPreference = 'Stop'

    Write-Verbose ($fdsocvxkljewqrjfdslk)
}

function CommandNotFoundTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
    )

    Set-StrictMode -Version 'Latest'
    $ErrorActionPreference = 'Stop'

    Invoke-SomeCommandfdfdsjkfsdaourewfsdrewmkl
}

function CmdletErrorActionStopTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        $Path = '4lkdfmlfu9jdsfkj09'
    )

    Resolve-Path $Path -ErrorAction Stop
}

function CreateMissingFileTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        $TaskContext,

        [Whiskey.Tasks.ValidatePath(Mandatory,AllowNonexistent,Create,PathType='File')]
        [String[]]$Path
    )

    $script:lastTaskBoundParameters = @{ 'Path' = $Path }
    foreach( $item in $Path )
    {
        if( -not (Test-Path -Path $item -PathType Leaf) )
        {
            Stop-WhiskeyTask -TaskContext $TaskContext -Message ('File "{0}" was not created by Whiskey.' -f $item)
        }
    }
}


function CreateMissingDirectoryTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        $TaskContext,

        [Whiskey.Tasks.ValidatePath(Mandatory,AllowNonexistent,Create,PathType='Directory')]
        [String[]]$Path
    )

    $script:lastTaskBoundParameters = @{ 'Path' = $Path }
    foreach( $item in $Path )
    {
        if( -not (Test-Path -Path $item -PathType Container) )
        {
            Stop-WhiskeyTask -TaskContext $TaskContext -Message ('Directory "{0}" was not created by Whiskey.' -f $item)
        }
    }
}

function CreateMissingItemwithPathTypeMissingTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        [Whiskey.Tasks.ValidatePath(Mandatory,AllowNonexistent,Create)]
        [String[]]$Path
    )
}

function WrappedTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        $TaskContext,

        [hashtable] $TaskParameter,

        [String] $Property1
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function NestedTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        $TaskContext,

        [hashtable]$TaskParameter,

        [String] $Property1,

        [String] $Property2
    )

    Invoke-WhiskeyTask -TaskContext $TaskContext -Parameter $TaskParameter -Name 'WrappedTask'
}

function ValidatePathWithGlobTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        [Whiskey.Tasks.ValidatePath(UseGlob,GlobExcludeParameter='Exclude')]
        [String[]]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function ValidateSinglePathWithGlobTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        [Whiskey.Tasks.ValidatePath(UseGlob,GlobExcludeParameter='Exclude')]
        [String]$Path
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function TaskWithParameterAliases
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [CmdletBinding()]
    param(
        [Alias('OldOne')]
        [String]$One,

        [Alias('OldTwo','ReallyOldTwo')]
        [String]$Two
    )

    $script:lastTaskBoundParameters = $PSBoundParameters
}

function GenerateOutputTask
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [String]$Output
    )

    $Output
}

function GenerateOutputTaskWithCmdletBinding
{
    [CmdletBinding()]
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
        [String]$Output
    )

    $Output
}

function RunsCommandThatSetsLastExitCodeTo1
{
    [CmdletBinding()]
    [ComponentModel.Composition.Export('Whiskey.Task')]
    param(
    )

    # Have to run powershell via Invoke-Expression otherwise when run by our Test-Whiskey.ps1 script, the commands fails
    # with an error that '-NonInteractive' is not a command.
    if ($PSVersionTable['PSEdition'] -eq 'Core')
    {
        Invoke-Expression 'pwsh -NoProfile -NonInteractive -Command ''exit 1'''
    }
    else
    {
        Invoke-Expression 'powershell -NoProfile -NonInteractive -Command ''exit 1'''
    }
}

function AliasedTaskWithMandatoryParameter
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:Aliases', 'AliasedTaskWithMandatoryParameter2')]
    param(
        [Whiskey.Context]$TaskContext,
        [hashtable]$TaskParameter,
        [String] $Mandatory,
        [string] $AnotherMandatory
    )

    if (-not $Mandatory)
    {
        Stop-WhiskeyTask "MandatoryParmaeter parameter is missing or doesn't have a value."
    }

    if (-not $AnotherMandatory)
    {
        Stop-WhiskeyTask "MandatoryParmaeter parameter is missing or doesn't have a value."
    }
}

function Invoke-TaskWithDifferentCommandName
{
    [ComponentModel.Composition.Export('Whiskey.Task')]
    [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'TaskWithDifferentCommandName')]
    param(
    )
}
