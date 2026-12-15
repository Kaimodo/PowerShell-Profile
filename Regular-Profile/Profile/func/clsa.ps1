<#PSScriptInfo
.VERSION 0.4
.AUTHOR Kai Krutscho
.PROJECTURI https://www.github.com/Kaimodo/PowerShell-Profile
.DESCRIPTION
    Alien-CLS
#>

function clsa {
    <#
    .SYNOPSIS
        Fancy cls
    .DESCRIPTION
        Clears the console and prints an ASCII alien in green.
    .EXAMPLE
        PS> clsa
    .NOTES
        Author: Kai Krutscho
    .LINK
        [1]: https://www.github.com/Kaimodo/PowerShell-Profile
    #>
    [CmdletBinding()]
    param()

    begin {
        $FunctionName = $MyInvocation.MyCommand.Name
        Write-Verbose "$FunctionName : Begin."
        $block = @"

.     .       .  .   . .   .   . .    +  .
	.     .  :     .    .. :. .___---------___.
		.  .   .    .  :.:. _".^ .^ ^.  '.. :"-_. .
	.  :       .  .  .:../:            . .^  :.:\.
		.   . :: +. :.:/: .   .    .        . . .:\
	.  :    .     . _ :::/:               .  ^ .  . .:\
	.. . .   . - : :.:./.                        .  .:\
	.      .     . :..|:                    .  .  ^. .:|
	.       . : : ..||        .                . . !:|
	.     . . . ::. ::\(                           . :)/
	.   .     : . : .:.|. ######              .#######::|
	:.. .  :-  : .:  ::|.#######           ..########:|
	.  .  .  ..  .  .. :\ ########          :######## :/
	.        .+ :: : -.:\ ########       . ########.:/
	.  .+   . . . . :.:\. #######       #######..:/
		:: . . . . ::.:..:.\           .   .   ..:/
	.   .   .  .. :  -::::.\.       | |     . .:/
		.  :  .  .  .-:.":.::.\             ..:/
	.      -.   . . . .: .:::.:.\.           .:/
.   .   .  :      : ....::_:..:\   ___.  :/
	.   .  .   .:. .. .  .: :.:.:\       :/
		+   .   .   : . ::. :.:. .:.|\  .:/|
		.         +   .  .  ...:: ..|  --.:|
.      . . .   .  .  . ... :..:.."(  ..)"
	.   .       .      :  .   .: ::/  .  .::\

"@
    }

    process {
        try {
            Write-Verbose "$FunctionName : Process"
            Clear-Host
            Write-Host -Object $block -ForegroundColor Green
        }
        catch {
            Write-Verbose "$FunctionName : Process.catch"
            Write-Warning "Error on line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)"
        }
    }

    end {
        Write-Verbose "$FunctionName : End."
    }
}