
#Requires -Version 5.1
Set-StrictMode -Version 'Latest'

BeforeAll {
    Set-StrictMode -Version 'Latest'

    & (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-WhiskeyTest.ps1' -Resolve)

    $script:testRoot = $null
    $script:failed = $false

    function GivenFile
    {
        param(
            $Path,
            $Content
        )

        $Content | Set-Content -Path (Join-Path -Path $script:testRoot -ChildPath $Path)
    }

    function ThenError
    {
        param(
            $MatchesRegex
        )

        $Global:Error | Should -Match $MatchesRegex
    }

    function ThenFailed
    {
        $script:failed | Should -BeTrue
    }

    function ThenFile
    {
        param(
            $Name,
            [switch]$Exists
        )

        Join-Path -Path $script:testRoot -ChildPath $Name | Should -Exist
    }

    function ThenTask
    {
        param(
            $Name,
            [switch]$Exists
        )

        Get-WhiskeyTask | Where-Object { $_.Name -eq $Name } | Should -Not -BeNullOrEmpty
    }

    function WhenLoading
    {
        [CmdletBinding()]
        param(
        )

        $Global:Error.Clear()
        try
        {
            [Whiskey.Context]$context = New-WhiskeyTestContext -ForDeveloper `
                                                            -ConfigurationPath (Join-Path -Path $script:testRoot -ChildPath 'whiskey.yml') `
                                                            -ForBuildRoot $script:testRoot
            $parameter =
                $context.Configuration['Build'] |
                Where-Object { $_.ContainsKey('LoadTask') } |
                ForEach-Object { $_['LoadTask'] }

            Invoke-WhiskeyTask -TaskContext $context -Name 'LoadTask' -Parameter $parameter
        }
        catch
        {
            Write-Error -ErrorRecord $_
            $script:failed = $true
        }
    }
}

Describe 'LoadTask' {
    BeforeEach {
        $script:failed = $false
        # Tasks get loaded into Whiskey's scope, so we have to unload it to clear any previosly loaded tasks.
        Remove-Module -Name 'Whiskey' -Force
        & (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-WhiskeyTest.ps1' -Resolve)
        $script:testRoot = New-WhiskeyTestRoot
    }

    It 'loads the task' {
        GivenFile task.ps1 @'
    function script:MyTask
    {
        [ComponentModel.Composition.Export('Whiskey.Task')]
        [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'Fubar')]
        param(
            [Parameter(Mandatory)]
            [Whiskey.Context]$TaskContext,

            [Parameter(Mandatory)]
            [hashtable]$TaskParameter
        )
    }
'@
        GivenFile 'whiskey.yml' @'
    Build:
    - LoadTask:
        Path: task.ps1
'@
        WhenLoading
        ThenTask 'Fubar' -Exists
    }

    It 'validates scope' {
        GivenFile task.ps1 @'
    function MyTask
    {
        [ComponentModel.Composition.Export('Whiskey.Task')]
        [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'Fubar')]
        param(
            [Parameter(Mandatory)]
            [Whiskey.Context]$TaskContext,

            [Parameter(Mandatory)]
            [hashtable]$TaskParameter
        )
    }
'@
        GivenFile 'whiskey.yml' @'
    Build:
    - LoadTask:
        Path: task.ps1
'@
        WhenLoading -ErrorAction SilentlyContinue
        ThenFailed
        ThenError -Matches 'is\ scoped\ correctly'
    }

    It 'works under parallel task' {
        GivenFile task.ps1 @'
    function script:MyTask
    {
        [ComponentModel.Composition.Export('Whiskey.Task')]
        [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'Fubar')]
        param(
            [Parameter(Mandatory)]
            [Whiskey.Context]$TaskContext,

            [Parameter(Mandatory)]
            [hashtable]$TaskParameter
        )

        New-Item -Path 'fubar' -ItemType 'File'
    }
'@
        GivenFile 'whiskey.yml' @'
    Build:
    - LoadTask:
        Path: task.ps1
    - Parallel:
        Queues:
        - Tasks:
            - Fubar
'@
        $context = New-WhiskeyContext -Environment 'Verification' -ConfigurationPath (Join-Path -Path $script:testRoot -ChildPath 'whiskey.yml')
        Invoke-WhiskeyBuild -Context $context
        ThenFile 'fubar' -Exists
    }

    It 'uses last of multiple tasks' {
        GivenFile task.ps1 @'
    function script:MyTask
    {
        [ComponentModel.Composition.Export('Whiskey.Task')]
        [ComponentModel.Composition.ExportMetadata('Whiskey:TaskName', 'Fubar')]
        param(
            [Parameter(Mandatory)]
            [Whiskey.Context]$TaskContext,

            [Parameter(Mandatory)]
            [hashtable]$TaskParameter
        )
    }
'@
        GivenFile 'whiskey.yml' @'
    Build:
    - LoadTask:
        Path: task.ps1
    - LoadTask:
        Path: task.ps1
'@
        $context = New-WhiskeyContext -Environment 'Verification' -ConfigurationPath (Join-Path -Path $script:testRoot -ChildPath 'whiskey.yml')
        Invoke-WhiskeyBuild -Context $context
        ThenTask 'Fubar' -Exists
    }
}