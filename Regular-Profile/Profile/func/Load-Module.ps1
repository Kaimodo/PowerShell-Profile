function Load-Module {
    <#
    .SYNOPSIS
        Install and Import Module.
    .DESCRIPTION
        Imports a module if available locally, or installs it from PSGallery and imports it.
    .PARAMETER Name
        The Name of the Module.
    .PARAMETER ArgumentList
        Arguments needed for importing the module.
    .PARAMETER PassThru
        Returns the imported module object.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Position = 1, Mandatory = $false)]
        [object[]]$ArgumentList,

        [switch]$PassThru
    )

    begin {
        $FunctionName = $MyInvocation.MyCommand.Name
        Write-Verbose "$FunctionName : Begin."
    }

    process {
        Write-Verbose "$(Get-TimeStamp -NoWrap) $FunctionName : Process '$Name'"

        $loaded = Get-Module -Name $Name -ErrorAction SilentlyContinue
        if ($loaded) {
            Write-Host "$(Get-TimeStamp) $FunctionName : Module '$Name' is already imported." -ForegroundColor Green
            if ($PassThru) { return $loaded }
            return
        }

        $importParams = @{
            Name        = $Name
            ErrorAction = 'Stop'
        }
        if ($PassThru) {
            $importParams['PassThru'] = $true
        }
        if ($PSBoundParameters.ContainsKey('ArgumentList') -and $null -ne $ArgumentList) {
            $importParams['ArgumentList'] = $ArgumentList
        }

        if (Get-Module -Name $Name -ListAvailable -ErrorAction SilentlyContinue) {
            Write-Host "$(Get-TimeStamp) $FunctionName : Importing '$Name'..." -ForegroundColor Green
            try {
                Import-Module @importParams
            }
            catch {
                Write-Warning "$(Get-TimeStamp) $FunctionName : Failed to import '$Name': $($_.Exception.Message)"
            }
            return
        }

        Write-Host "$(Get-TimeStamp) $FunctionName : Module '$Name' not found locally, checking gallery..." -ForegroundColor Yellow
        try {
            $galleryMod = Find-Module -Name $Name -ErrorAction Stop | Where-Object { $_.Name -eq $Name }
            if ($galleryMod) {
                Write-Host "$(Get-TimeStamp) $FunctionName : Installing '$Name'..." -ForegroundColor Blue
                Install-Module -Name $Name -Scope CurrentUser -Force -ErrorAction Stop
                Import-Module @importParams
            }
            else {
                Write-Warning "$(Get-TimeStamp) $FunctionName : Module '$Name' not found in online gallery."
            }
        }
        catch {
            Write-Warning "$(Get-TimeStamp) $FunctionName : Error handling module '$Name': $($_.Exception.Message)"
        }
    }

    end {
        Write-Verbose "$FunctionName : End."
    }
}