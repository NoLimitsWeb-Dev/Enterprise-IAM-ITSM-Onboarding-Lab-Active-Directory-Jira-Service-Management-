<#
.SYNOPSIS
    Live Integration Agent connecting Jira Service Management (*********************.atlassian.net)
    to BankHQ-DC Active Directory (Apex Commercial Bank HQ).
#>

Import-Module ActiveDirectory

# --- CONFIGURATION (Paste your API token on line 12) ---
$JiraBaseUrl  = "https://*****************.atlassian.net"
$JiraEmail    = "nolimitsweb.soc@yahoo.com"
$JiraApiToken = "**************************************************************************************************************"
$ProjectKey   = "ABISD"
# -------------------------------------------------------

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$AuthBytes  = [System.Text.Encoding]::ASCII.GetBytes("${JiraEmail}:${JiraApiToken}")
$AuthHeader = @{
    "Authorization" = "Basic " + [Convert]::ToBase64String($AuthBytes)
    "Content-Type"  = "application/json"
}

Write-Host "Connecting to Jira Cloud ($JiraBaseUrl) and discovering custom field IDs..." -ForegroundColor Cyan

$AllFields       = Invoke-RestMethod -Uri "$JiraBaseUrl/rest/api/3/field" -Headers $AuthHeader -Method Get
$FieldEmployeeID = ($AllFields | Where-Object { $_.name -eq "Employee ID" }).id
$FieldDepartment = ($AllFields | Where-Object { $_.name -eq "Department" }).id
$FieldJobTitle   = ($AllFields | Where-Object { $_.name -eq "Job Title" }).id

Write-Host "[VERIFIED FIELDS] Employee ID: $FieldEmployeeID | Department: $FieldDepartment | Job Title: $FieldJobTitle" -ForegroundColor Green

$Depts = @(
    "Corporate_Banking",
    "Treasury_Markets",
    "Risk_Compliance",
    "IT_Cybersecurity",
    "Finance_Accounting",
    "Operations_Settlement",
    "Human_Resources",
    "Retail_Banking"
)

foreach ($D in $Depts) {
    if (-not (Get-ADGroup -Filter "Name -eq 'GRP_$D'")) {
        New-ADGroup -Name "GRP_$D" -GroupScope Global -GroupCategory Security
        Write-Host "[AD SETUP] Created RBAC Security Group: GRP_$D" -ForegroundColor Cyan
    }
}

# Fetch all In Progress tickets in ABISD and filter labels locally in PowerShell
$Jql = [uri]::EscapeDataString("project = $ProjectKey AND status = 'In Progress'")
$SearchUri = "$JiraBaseUrl/rest/api/3/search/jql?jql=$Jql&fields=summary,labels,$FieldEmployeeID,$FieldDepartment,$FieldJobTitle"

Write-Host "`n=== Apex Commercial Bank HQ: Live Jira-to-AD Sync Agent Running (Polling every 15s) ===" -ForegroundColor Cyan

while ($true) {
    try {
        $Result = Invoke-RestMethod -Uri $SearchUri -Headers $AuthHeader -Method Get

        foreach ($Issue in $Result.issues) {
            # Skip if already provisioned or if Employee ID is blank (e.g., subtasks)
            if ($Issue.fields.labels -contains "AD_Provisioned") { continue }
            if (-not $Issue.fields.$FieldEmployeeID) { continue }

            $TicketKey  = $Issue.key
            $FullName   = $Issue.fields.summary.Trim()
            $EmployeeID = $Issue.fields.$FieldEmployeeID.Trim()
            $Department = $Issue.fields.$FieldDepartment.value
            $JobTitle   = $Issue.fields.$FieldJobTitle.value

            Write-Host "`n[APPROVED TICKET DETECTED] $TicketKey | $FullName ($EmployeeID) | Dept: $Department" -ForegroundColor Yellow

            # 1. Build Username & Resolve Target Departmental OU
            $NameParts      = $FullName -split "\s+"
            $FirstName      = $NameParts[0]
            $LastName       = $NameParts[-1]
            $SamAccountName = ("$FirstName.$LastName").ToLower()
            $Domain         = (Get-ADDomain).DNSRoot
            $TargetOU       = (Get-ADOrganizationalUnit -Filter "Name -eq '$Department'").DistinguishedName
            $SecurityGroup  = "GRP_$Department"
            $TempPassword   = ConvertTo-SecureString "ApexBank2026!" -AsPlainText -Force

            # 2. Provision Active Directory Account on BankHQ-DC
            New-ADUser `
                -Name $FullName `
                -GivenName $FirstName `
                -Surname $LastName `
                -SamAccountName $SamAccountName `
                -UserPrincipalName "$SamAccountName@$Domain" `
                -EmployeeID $EmployeeID `
                -Department $Department `
                -Title $JobTitle `
                -Company "Apex Commercial Bank HQ" `
                -Path $TargetOU `
                -AccountPassword $TempPassword `
                -ChangePasswordAtLogon $true `
                -Enabled $true

            Add-ADGroupMember -Identity $SecurityGroup -Members $SamAccountName
            Write-Host "[AD PROVISIONED] $SamAccountName created in $TargetOU & added to $SecurityGroup" -ForegroundColor Green

            # 3. Post Audit Confirmation Comment Back to Jira Ticket
            $CommentText = "Active Directory Provisioning Complete on BankHQ-DC:`n- Username: $SamAccountName@$Domain`n- Employee ID: $EmployeeID`n- Target OU: $TargetOU`n- RBAC Security Group: $SecurityGroup"
            $CommentPayload = @{
                body = @{
                    type    = "doc"
                    version = 1
                    content = @(
                        @{
                            type    = "paragraph"
                            content = @( @{ type = "text"; text = $CommentText } )
                        }
                    )
                }
            } | ConvertTo-Json -Depth 6

            Invoke-RestMethod -Uri "$JiraBaseUrl/rest/api/3/issue/$TicketKey/comment" -Headers $AuthHeader -Method Post -Body $CommentPayload | Out-Null

            # 4. Tag Ticket as Provisioned so it never runs twice
            $LabelPayload = @{ update = @{ labels = @( @{ add = "AD_Provisioned" } ) } } | ConvertTo-Json -Depth 4
            Invoke-RestMethod -Uri "$JiraBaseUrl/rest/api/3/issue/$TicketKey" -Headers $AuthHeader -Method Put -Body $LabelPayload | Out-Null

            Write-Host "[JIRA UPDATED] Audit comment & 'AD_Provisioned' label posted to $TicketKey" -ForegroundColor Cyan
        }
    } catch {
        Write-Warning "Sync check warning: $_"
    }

    Start-Sleep -Seconds 15
}
