
function Get-WhiskeyTask
{
    <#
    .SYNOPSIS
    Returns a list of available Whiskey tasks.

    .DESCRIPTION
    The `Get-WhiskeyTask` function returns a list of all available Whiskey tasks. Obsolete tasks are not returned. If
    you also want obsolete tasks returned, use the `-Force` switch.

    .EXAMPLE
    Get-WhiskeyTask

    Demonstrates how to get a list of all non-obsolete Whiskey tasks.

    .EXAMPLE
    Get-WhiskeyTask -Force

    Demonstrates how to get a list of all Whiskey tasks, including those that are obsolete.
    #>
    [CmdLetBinding()]
    param(
        # Return tasks that are obsolete. Otherwise, no obsolete tasks are returned.
        [switch]$Force
    )

    Set-StrictMode -Version 'Latest'
    Use-CallerPreference -Cmdlet $PSCmdlet -SessionState $ExecutionContext.SessionState

    [Management.Automation.FunctionInfo]$functionInfo = $null;

    Get-Command -CommandType Function |
        ForEach-Object {
            $functionInfo = $_

            $attrs = $functionInfo.ScriptBlock.Attributes

            $legacyTaskAttr = $attrs | Where-Object { $_ -is [Whiskey.TaskAttribute] }
            if ($legacyTaskAttr)
            {
                $legacyTaskAttr |
                    ForEach-Object {
                        $_.CommandName = $functionInfo.Name

                        $task = [Whiskey_Task]::New($_.Name)
                        $task.Aliases = $_.Aliases
                        $task.CommandName = $_.CommandName
                        $task.DefaultParameterName = $_.DefaultParameterName
                        $task.Obsolete = $_.Obsolete
                        $task.ObsoleteMessage = $_.ObsoleteMessage
                        $task.Platform = $_.Platform
                        $task.SupportsClean = $_.SupportsClean
                        $task.SupportsInitialize = $_.SupportsInitialize
                        $task.WarnWhenUsingAlias = $_.WarnWhenUsingAlias
                        return $task
                    } |
                    Write-Output
                return
            }

            $exportAttr =
                $attrs |
                Where-Object { $_ -is [ComponentModel.Composition.ExportAttribute] } |
                Where-Object 'ContractName' -eq 'Whiskey.Task'

            if (-not $exportAttr)
            {
                return
            }

            $metadataAttrs =
                $attrs |
                Where-Object { $_ -is [ComponentModel.Composition.ExportMetadataAttribute] } |
                Where-Object 'Name' -Like 'Whiskey:*'

            $taskName =
                $metadataAttrs | Where-Object 'Name' -EQ 'Whiskey:TaskName' | Select-Object -ExpandProperty 'Value'
            if (-not $taskName)
            {
                $taskName = $functionInfo.Name
            }

            $task = [Whiskey_Task]::New($taskName)
            $task.CommandName = $functionInfo.Name

            $taskPropNames =
                $task |
                Get-Member -MemberType Property |
                Where-Object 'Name' -NotIn @('Name', 'CommandName', 'Obsolete', 'ObsoleteMessage') |
                Select-Object -ExpandProperty 'Name'

            foreach ($taskPropName in $taskPropNames)
            {
                $metadataAttr = $metadataAttrs | Where-Object 'Name' -EQ "Whiskey:${taskPropName}"
                if (-not $metadataAttr)
                {
                    continue
                }

                $task.$taskPropName = $metadataAttr.Value
            }

            $obsoleteAttr = $attrs | Where-Object { $_ -is [ObsoleteAttribute] }
            if ($obsoleteAttr)
            {
                $task.Obsolete = $true
                $task.ObsoleteMessage = $obsoleteAttr.Message
            }

            $task | Write-Output
        } |
        Where-Object { $Force -or -not $_.Obsolete } |
        Write-Output
}