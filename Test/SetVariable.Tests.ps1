
#Requires -Version 5.1
Set-StrictMode -Version 'Latest'

BeforeAll {
    Set-StrictMode -Version 'Latest'

    & (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-WhiskeyTest.ps1' -Resolve)

    $script:context = $null
    $script:failed = $true

    function GivenRunMode
    {
        param(
            $RunMode
        )

        $script:context.RunMode = $RunMode
    }

    function GivenVariable
    {
        param(
            $Name,
            $Value
        )

        Add-WhiskeyVariable -Context $script:context -Name $Name -Value $Value
    }

    function WhenCallingTask
    {
        [CmdletBinding()]
        param(
            $Parameter
        )

        $script:failed = $false
        $Global:Error.Clear()
        try
        {
            Invoke-WhiskeyTask -TaskContext $script:context -Name 'SetVariable' -Parameter $Parameter
        }
        catch
        {
            Write-Error $_
            $script:failed = $true
        }
    }

    function ThenTaskFailed
    {
        param(
            $Regex
        )

        $script:failed | Should -BeTrue
        $Global:Error | Should -Match $Regex
    }

    function ThenVariable
    {
        param(
            $Name,
            $Is
        )

        $script:context.Variables[$Name] | Should -Be $Is
    }
}

Describe 'SetVariable' {
    BeforeEach {
        $script:context = New-WhiskeyTestContext -ForBuildServer -ForBuildRoot $TestDrive
    }

    It 'adds new variables' {
        WhenCallingTask @{ Variable1 = 'Value1' }
        ThenVariable 'Variable1' -Is 'Value1'
    }

    It 'adds multiple variables' {
        WhenCallingTask @{ Variable1 = 'Value1' ; Variable2 = 'Value 2' }
        ThenVariable 'Variable1' -Is 'Value1'
        ThenVariable 'Variable2' -Is 'Value 2'
    }

    It 'sets existing variable' {
        GivenVariable 'Variable1' 'Value1'
        WhenCallingTask @{ Variable1 = 'Value2' }
        ThenVariable 'Variable1' -Is 'Value2'
    }

    It 'does not allow setting built-in variables' {
        WhenCallingTask @{ 'WHISKEY_SCM_BRANCH' = 'fubar' } -ErrorAction SilentlyContinue
        ThenTaskFailed ([regex]::Escape('is a built-in Whiskey variable'))
    }

    It 'runs in clean mode' {
        GivenRunMode 'Clean'
        WhenCallingTask @{ 'InCleanMode' = 'true' }
        ThenVariable 'InCleanMode' -Is 'true'
    }

    It 'runs in initialize mode' {
        GivenRunMode 'Initialize'
        WhenCallingTask @{ 'InInitializeMode' = 'true' }
        ThenVariable 'InInitializeMode' -Is 'true'
    }

    It 'allows emtpy variable value' {
        WhenCallingTask @{ 'Variable1' = '' }
        ThenVariable 'Variable1' -Is ''
    }

    It 'allows defining and using task in the same definition' {
        WhenCallingTask ([ordered]@{ Variable1 = 'Value1' ; 'Variable2' = '$(Variable1):latest' })
        ThenVariable 'Variable1' -Is 'Value1'
        ThenVariable 'Variable2' -Is 'Value1:latest'
    }
}