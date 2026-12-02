# update this for each user
$fname = Read-Host 'Enter the users first name'
$lname = Read-Host 'Enter the users last name'
$userlogin = $fname + $lname.Substring(0,1)
$useremail = $userlogin + "@cleanfleet.org"


#constants
$useremail = $userlogin + "@cleanfleet.org"
$o365 = "########-75af-4f8e-b61f-########"
$mde = "########-a2b7-4360-8d07-########"
$atp = "########-f096-40de-a3e9-########"
$DSteam = "########-5760-481e-b2bc-########"
$Allhandsteam = "########-623c-4817-9bd5-########"

#creates user locally
$splat = @{
    Name = $firstname + ' ' + $lastname
    GivenName = $firstname
    Surname = $lastname
    AccountPassword = $ppassword
    Enabled = $true
    UserPrincipalName = $useremail
    SamAccountName = $userlogin
    Path = "OU=Users,OU=Cleanfleet,DC=GlostoneTrucking,DC=local"
}
New-ADUser @splat

Add-ADGroupMember -Identity "Cleanfleet Usr" -Members $userlogin -Confirm:$false

Start-Sleep -Seconds 10


$credential = Get-Credential
Import-Module -UseWindowsPowerShell -Name ADSync;
Start-ADSyncSyncCycle -PolicyType Initial
Import-Module Microsoft.Graph.Entra

# Run this stuff to sync with the online office365 portal
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
Connect-MgGraph -Scopes "User.Read.All","Group.ReadWrite.All"
Connect-ExchangeOnline -Credential $credential
Connect-MicrosoftTeams -Credential $credential
Start-Sleep -Seconds 45

# These things actually do the work; Setting licenses, distribution lists, teams groups, 
Set-EntraUser -UserId $useremail -UsageLocation "US"
Start-Sleep -Seconds 5
Add-DistributionGroupMember -Identity "All Cleanfleet" -Member $useremail
Add-DistributionGroupMember -Identity "All Hands" -Member $useremail
Add-UnifiedGroupLinks -Identity "Driver Services Team" -LinkType Members -Links $useremail -Confirm:$false
Add-UnifiedGroupLinks -Identity "All Hands Team" -LinkType Members -Links $useremail -Confirm:$false
Set-MgUserLicense -UserId $useremail -AddLicenses @{SkuID = $o365} -RemoveLicenses @()
Set-MgUserLicense -UserId $useremail -AddLicenses @{SkuID = $mde} -RemoveLicenses @()
Set-MgUserLicense -UserId $useremail -AddLicenses @{SkuID = $atp} -RemoveLicenses @()
Add-TeamUser -user $useremail -GroupId $Allhandsteam -Role Member
Add-TeamUser -user $useremail -GroupId $DSteam -Role Member
