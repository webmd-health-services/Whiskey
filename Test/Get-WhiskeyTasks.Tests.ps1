
#Requires -Version 5.1
Set-StrictMode -Version 'Latest'

BeforeAll {
    Set-StrictMode -Version 'Latest'

    & (Join-Path -Path $PSScriptRoot -ChildPath 'Initialize-WhiskeyTest.ps1' -Resolve)

    Import-WhiskeyTestTaskModule

    $script:expectedTasks = @{}
    foreach( $cmd in (Get-Command -Module 'WhiskeyTestTasks') )
    {
        if( $cmd.Name -like 'DuplicateTask*' )
        {
            continue
        }

        $exportAttr =
            $cmd.ScriptBlock.Attributes |
            Where-Object { $_ -is [ComponentModel.Composition.ExportAttribute] } |
            Where-Object 'ContractName' -EQ 'Whiskey.Task'
        if (-not $exportAttr)
        {
            continue
        }

        $taskName =
            $cmd.ScriptBlock.Attributes |
            Where-Object { $_ -is [ComponentModel.Composition.ExportMetadataAttribute] } |
            Where-Object 'Name' -EQ 'Whiskey.TaskName' |
            Select-Object -ExpandProperty 'Name'
        if (-not $taskName)
        {
            $taskName = $cmd.Name
        }

        $script:expectedTasks[$taskName] = [pscustomobject]@{ Name = $taskName ; Command = $cmd }
    }

    $script:expectedTasks.Keys | Should -Not -BeNullOrEmpty
    $script:tasks = Get-WhiskeyTask
    $script:tasks | Should -Not -BeNullOrEmpty
}

Describe 'Get-WhiskeyTasks' {
    It 'returns task objects' {
        $script:tasks.Count | Should -BeGreaterThan ($expectedTasks.Count - 1)
        $script:tasks | ForEach-Object { $_.GetType().Name | Should -Be 'Whiskey_Task' }
        $script:expectedTasks.Keys |
            Where-Object { $script:tasks | Where-Object 'Name' -EQ $_ } |
            Should -Not -BeNullOrEmpty

        $script:tasks | Where-Object 'Obsolete' -EQ $true | Should -BeNullOrEmpty
    }

    It 'returns obsolete tasks' {
        Get-WhiskeyTask -Force | Where-Object 'Obsolete' -EQ $true | Should -Not -BeNullOrEmpty
    }

    It 'sets default values' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'NoOpTask'
        $task | Should -Not -BeNullOrEmpty
        ,$task.Aliases | Should -BeOfType ([Collections.Generic.List[String]])
        $task.Obsolete | Should -Be $false
        $task.ObsoleteMessage | Should -Be $null
        $task.Platform | Should -Be 'All'
        $task.Platform.GetType().Name | Should -Be 'Whiskey_Platform'
        $task.SupportsClean | Should -Be $false
        $task.SupportsInitialize | Should -Be $false
        $task.WarnWhenUsingAlias | Should -Be $false
    }

    It 'sets aliases' {
        $task = $script:tasks | Where-Object Name -EQ 'AliasedTask'
        $task | Should -Not -BeNullOrEmpty
        $task.Aliases.ToArray() | Should -Be @('OldAliasedTaskName','AnotherOldAliasedTaskName')
    }

    It 'sets command name' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'TaskWithDifferentCommandName'
        $task | Should -Not -BeNullOrEmpty
        $task.CommandName | Should -Be 'Invoke-TaskWithDifferentCommandName'
    }

    It 'sets default parameter name' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'DefaultParameterNameTask'
        $task | Should -Not -BeNullOrEmpty
        $task.DefaultParameterName | Should -Be 'TheDefaultParam'
    }

    It 'sets obsolete' {
        $task = Get-WhiskeyTask -Force | Where-Object 'Name' -EQ 'ObsoleteTask'
        $task | Should -Not -BeNullOrEmpty
        $task.Obsolete | Should -Be $true
    }

    It 'sets obsolete message' {
        $task = Get-WhiskeyTask -Force | Where-Object 'Name' -EQ 'ObsoleteWithCustomMessageTask'
        $task | Should -Not -BeNullOrEmpty
        $task.ObsoleteMessage | Should -Be 'Use the NonObsoleteTask instead.'
    }

    It 'sets platform' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'LinuxOnlyTask'
        $task | Should -Not -BeNullOrEmpty
        $task.Platform | Should -Be 'Linux'
        $task = $script:tasks | Where-Object 'Name' -EQ 'MacOSOnlyTask'
        $task | Should -Not -BeNullOrEmpty
        $task.Platform | Should -Be 'MacOS'
        $task = $script:tasks | Where-Object 'Name' -EQ 'WindowsOnlyTask'
        $task | Should -Not -BeNullOrEmpty
        $task.Platform | Should -Be 'Windows'
        $task = $script:tasks | Where-Object 'Name' -EQ 'WindowsAndLinuxTask'
        $task | Should -Not -BeNullOrEmpty
        $task.Platform | Should -Be 'Windows, Linux'
    }

    It 'sets supports clean' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'SupportsCleanTask'
        $task | Should -Not -BeNullOrEmpty
        $task.SupportsClean | Should -Be $true
    }

    It 'sets supports clean' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'SupportsInitializeTask'
        $task | Should -Not -BeNullOrEmpty
        $task.SupportsInitialize | Should -Be $true
    }

    It 'sets warn when using alias' {
        $task = $script:tasks | Where-Object 'Name' -EQ 'ObsoleteAliasTask'
        $task | Should -Not -BeNullOrEmpty
        $task.WarnWhenUsingAlias | Should -Be $true
    }
}
