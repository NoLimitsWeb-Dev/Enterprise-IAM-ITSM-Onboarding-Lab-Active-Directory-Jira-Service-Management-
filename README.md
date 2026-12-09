<img width="1917" height="907" alt="image" src="https://github.com/user-attachments/assets/4071b7a3-afd9-4081-8b4b-6e6a914862c6" />

# Apex Commercial Bank HQ — Enterprise IAM & ITSM Onboarding Lab (Active Directory + Jira Service Management)

An end-to-end Identity and Access Management (IAM) and IT Service Management (ITSM) home lab simulating **Apex Commercial Bank HQ (`BankHQ-DC`)** with **500 active employees (`BNK0001`–`BNK0500`)**. This project integrates an existing **Windows Server 2022 Active Directory Domain Controller** on VirtualBox with **Jira Service Management (JSM)** to enforce role-based access control (RBAC), manager approval gates, and automated PowerShell user provisioning.

---

## Table of Contents
- [Project Overview](#-project-overview)
- [Architecture & Workflow](#-architecture--workflow)
- [Tech Stack](#-tech-stack)
- [VirtualBox Lab Isolation & Snapshot Strategy](#-virtualbox-lab-isolation--snapshot-strategy)
- [Active Directory Structure (`Apex Commercial Bank HQ`)](#-active-directory-structure-apex-commercial-bank-hq)
- [Jira Service Management Configuration](#-jira-service-management-configuration)
- [PowerShell Provisioning Script](#-powershell-provisioning-script)
- [End-to-End Testing & Proof of Work](#-end-to-end-testing--proof-of-work)
- [Key Takeaways & Skills Demonstrated](#-key-takeaways--skills-demonstrated)

---

## Project Overview

In regulated banking environments like **Apex Commercial Bank HQ**, granting system access requires strict audit trails, least-privilege enforcement, and documented management sign-off. This lab eliminates manual onboarding bottlenecks by connecting a Jira Service Management intake portal directly to a live 500-user Active Directory environment (`BNK0001` through `BNK0500`).

### Key Objectives
* **Integrate Live Enterprise Scale:** Connect an existing 500-staff Windows Server 2022 Domain Controller (`BankHQ-DC`) across 8 core banking departments to an ITSM ticketing workflow without rebuilding infrastructure.
* **Enforce Compliance Controls:** Require Line Manager approval before unlocking IT provisioning tasks.
* **Standardize Provisioning:** Generate ready-to-run PowerShell commands using Jira Smart Values that automatically assign the next sequential Employee ID (`BNK0501+`), target Department OU, Job Title, and RBAC Security Group.

---

## Architecture & Workflow

```
+-----------------------+       +-----------------------------------+       +----------------------------------+
|   HR / Hiring Manager | ----> |   Jira Service Management (JSM)   | ----> |     Compliance Approval Gate     |
| (Submits Portal Form) |       |  - Apex Bank Staff Onboarding     |       |  - Line Manager Sign-Off         |
+-----------------------+       |  - Captures Dept, Title, Emp ID   |       |  - Audit Trail Logged in Ticket  |
                                +-----------------------------------+       +----------------------------------+
                                                                                              |
                                                                                              v (Approved)
+-----------------------+       +-----------------------------------+       +----------------------------------+
| VirtualBox BankHQ-DC  | <---- |   IT Admin Executes Provisioning  | <---- |      Jira Automation Engine      |
|  - Windows Server 2022|       |  - Runs PowerShell Script on DC   |       |  - Creates 3 Provisioning Tasks  |
|  - 500 Staff (BNK0001 |       |  - Assigns OU, Title & RBAC Grp  |       |  - Outputs PowerShell Command    |
|    to BNK0500)        |       +-----------------------------------+       +----------------------------------+
+-----------------------+


```

---


## Tech Stack

• Virtualization: Oracle VM VirtualBox (BankHQ-DC Windows Server 2022, Win10-Client)

• Directory Services: Active Directory Domain Services (AD DS), DNS, Group Policy Management

• ITSM & Ticketing: Jira Service Management (Cloud)

• Automation & Scripting: PowerShell (ActiveDirectory module), Jira Automation Rules & Smart Values

---

## VirtualBox Lab Isolation & Snapshot Strategy

Modifying an Active Directory database containing 500 active employee objects (BNK0001–BNK0500) carries operational risk. To protect the clean BankHQ-DC baseline while testing automation scripts:

* Snapshot

1. Click Machine in the top menu bar.

2. Select Take Snapshot.... 

3. Name and save your snapshot. Enter **Before-Jira-Onboarding-Lab** as the snapshot name, add a brief description like "Clean 500-staff AD baseline prior to Jira PowerShell provisioning tests", and click OK.

<img width="1271" height="820" alt="image" src="https://github.com/user-attachments/assets/35e78d5a-ef38-47ea-b8b9-b8ce6e821e21" />

• Baseline Protection: Created a pre-deployment snapshot (Before-Jira-Onboarding-Lab) on BankHQ-DC inside VirtualBox before running any provisioning scripts.

• Instant Rollback: Allows immediate restoration to the exact 500-staff state after testing and capturing documentation screenshots without consuming an extra 30+ GB of disk space.

<img width="1270" height="821" alt="image" src="https://github.com/user-attachments/assets/8c94115e-06fc-4eb2-86fa-dfeeec5cca53" />

---

## Active Directory Structure (Apex Commercial Bank HQ)

The directory houses 500 staff members (BNK0001–BNK0500) structured across 8 core banking departments. User accounts follow the standardized firstname.lastname SamAccountName convention.

## Departmental Distribution & RBAC Mapping

|  Department (Department / OU)  |  Staff Count  |  Standard Job Title (Title)  |  RBAC Security Group  |  Permissions & GPO Baseline  |
|  :---  |  :---  |  :---  |  :---  |  :---  |
|	Corporate_Banking	|	63	|	Corporate Relationship Manager	|	GRP_Corporate_Banking	|	Corporate CRM & commercial lending portal access; VPN enabled	|
|	Treasury_Markets	|	63	|	Treasury & FX Analyst	|	GRP_Treasury_Markets	|	FX trading & liquidity terminal access; strict session timeout	|
|	Risk_Compliance	|	63	|	AML & Risk Compliance Officer	|	GRP_Risk_Compliance	|	Read-only AML monitoring & audit log access; compliance reporting	|
|	IT_Cybersecurity	|	63	|	Core Banking & Security Engineer	|	GRP_IT_Cybersecurity	|	Delegated admin rights for Bank_Users OU & security tooling	|
|	Finance_Accounting	|	62	|	Financial Control Specialist	|	GRP_Finance_Accounting	|	ERP & general ledger access; restricted financial file shares	|
|	Operations_Settlement	|	62	|	Payment & SWIFT Settlement Officer	|	GRP_Operations_Settlement	|	SWIFT & interbank settlement portal; USB storage blocked via GPO	|
|	Human_Resources	|	62	|	HR & Talent Partner	|	GRP_Human_Resources	|	HRIS access; authorized to submit JSM onboarding/offboarding tickets	|
|	Retail_Banking	|	62	|	Retail Banking Officer	|	GRP_Retail_Banking	|	Core branch teller system; 3-minute idle screen lock via GPO	|
|	Total Active Staff	|	500	|	8 Standardized Roles	|	8 RBAC Groups	|	Company: Apex Commercial Bank HQ	|

---


## Jira Service Management Configuration

To configure the Apex Bank Staff Onboarding request type in Jira Service Management, create the custom fields first so they can be added as dropdowns to the portal form.

### Step 1: Let's Create My Custom Fields

We need three custom fields (Employee ID, Department, and Job Title) before building the form.

1. Click the Settings gear icon in the top-right corner of Jira and select Work items.

<img width="1911" height="952" alt="image" src="https://github.com/user-attachments/assets/ca8ba826-9a8b-424a-ace2-7740ec93f28e" />

2. In the left sidebar under Fields, click fields and then click Create new field in the top-right.

<img width="1912" height="917" alt="image" src="https://github.com/user-attachments/assets/6814c98a-d629-48bb-b968-4ab0e2589adf" />

3. Create the Employee ID field:
	
	• Select Short text (plain text only).
	
	• Name it Employee ID, click Create, and check the boxes to associate it with your IT Service Project screens, then click Update.

<img width="455" height="842" alt="image" src="https://github.com/user-attachments/assets/a4b08792-253e-4f8d-bff9-c63868acbbd3" />
<img width="1916" height="892" alt="image" src="https://github.com/user-attachments/assets/0ffd7a79-ad56-46c0-b8d5-80392e19b744" />

---

### Link Employee ID to Your Project

1. Check the Scheme Box: On the right-hand panel under Add Employee ID to field scheme, check the Default Field Scheme box next to Jira Service Management Field Configuration Scheme for Space IT.

2. Save Your Selection: Scroll down on that right-hand panel click Add button (if no blue button appears, checking the box applies it immediately—then click the X next to Add Employee ID to field scheme to close the panel).

<img width="1917" height="900" alt="image" src="https://github.com/user-attachments/assets/b0b72d00-c80a-410e-8959-3830c2c6de99" />
<img width="1916" height="911" alt="image" src="https://github.com/user-attachments/assets/e5d9b57e-86b5-421c-8ee1-b5665f5a2574" />

---

### Create the Department Dropdown Field:
	
• Click the blue Create new field button at the top right.

• Choose Select List (single choice), name it Department:

* Click + Add option. An input text box will appear right below Options.

* Type the first department (Corporate_Banking) and press Enter to open the next box.

* Let's Repeat for all remaining 7 departments using these exact names so they match the Active Directory OUs and PowerShell script:
	
	• Treasury_Markets
	• Risk_Compliance
	• IT_Cybersecurity
	• Finance_Accounting
	• Operations_Settlement
	• Human_Resources
	• Retail_Banking

<img width="1917" height="906" alt="image" src="https://github.com/user-attachments/assets/ad6cbed1-4c51-4fc2-abaa-223339e3a088" />

* Click Create: Once all 8 options are listed, let's click the Create button in the bottom-right corner and link it to your field scheme just like I did for Employee ID.

<img width="1916" height="911" alt="image" src="https://github.com/user-attachments/assets/239a319f-b46e-442c-815a-eb7a3eb51e5f" />

---

### Create the Job Title dropdown field:

• Click Create custom field, select Select List (single choice), and click Next.

• Name it Job Title and add these exact 8 options one by one:
	
	• Corporate Relationship Manager
	• Treasury & FX Analyst
	• AML & Risk Compliance Officer
	• Core Banking & Security Engineer
	• Financial Control Specialist
	• Payment & SWIFT Settlement Officer
	• HR & Talent Partner
	• Retail Banking Officer

<img width="1916" height="902" alt="image" src="https://github.com/user-attachments/assets/7104de90-bee4-4198-a229-1a9c880585fa" />

• Click Create, associate it with your IT Service Project screens, and click add fields to scheme.

<img width="1916" height="906" alt="image" src="https://github.com/user-attachments/assets/8780992e-84bf-48a1-861f-e6f76a8aa76d" />

---

### Step 2: Create the Custom Request Type

Now Let's return to the project to build the portal intake form.

1. Go back to your IT Service Project and click Project settings at the bottom of the left sidebar.

<img width="1917" height="916" alt="Screenshot 2026-12-07 181527" src="https://github.com/user-attachments/assets/772d8f98-1b87-4399-b4e0-3d4a125d47a2" />

* Look at the open dropdown menu on the left side of your screen right under Switch settings (System, Jira apps, Spaces, Work items).
* Click Work items.
* Click on IT Service... from the list of spaces that appears.
<img width="1917" height="907" alt="image" src="https://github.com/user-attachments/assets/c2ab2254-9024-4134-85ca-4716beb41211" />

2. Name Your Space:
	• Name: Apex Bank IT Service Desk
	• Key: ABISD
	• Team type: Click the dropdown and select Information technology (or  IT support/ Operations—whichever IT option appears in that list). This configures default IT 		service desk queues and request categories.
	• Channel access: Leave this set to Open so you can easily test submitting onboarding requests from the customer Help Center portal without permission blocks.
<img width="1902" height="891" alt="image" src="https://github.com/user-attachments/assets/f6df52c8-4bc6-4e5b-8967-4a5bb3661535" />
<img width="1912" height="490" alt="image" src="https://github.com/user-attachments/assets/d09f8a46-d7fb-4a09-8292-317a1ffeaba0" />

	• Click Create space.

<img width="1917" height="907" alt="image" src="https://github.com/user-attachments/assets/0b61ca79-62e1-4715-8b9b-0e5d85da406e" />

• Click Continue to space.

---

### Open Request Types in Your Space

1. Click the blue Continue to space button in the bottom-right corner.

<img width="1917" height="917" alt="image" src="https://github.com/user-attachments/assets/1ff314e5-6a92-4a59-9f56-9b0b0fa69fb5" />

2. Hover mouse over Apex Bank IT Service Desk and click the ... (More actions) icon on the right side of that row.
3. Select Space settings from the dropdown menu.
<img width="1915" height="901" alt="image" src="https://github.com/user-attachments/assets/590ca8b6-d337-4e0b-a0da-d8b92043f671" />
<img width="1905" height="911" alt="image" src="https://github.com/user-attachments/assets/e38e437d-779f-4cce-a884-001911696d8c" />

4. In the left sidebar, click > Request management.
5. Click Request types from the dropdown list.

<img width="1902" height="910" alt="image" src="https://github.com/user-attachments/assets/be60fcf8-ac51-4ca0-b8c1-3cda97666d50" />

6. Click Service requests (the indented item right underneath Request types).

<img width="1917" height="912" alt="image" src="https://github.com/user-attachments/assets/4e993b2b-9d39-4abc-8fd4-3bccba121426" />

7. On the main page that opens on the right and click the Create request type button in the top-right corner.
8. Choose Create blank (in the dropdown menu).

<img width="1912" height="903" alt="image" src="https://github.com/user-attachments/assets/dffc793a-cddc-4819-ad40-9d1aea000d2e" />

---

### Fill in the Creation Pop-Up

1. Name: Apex Bank Staff Onboarding

2. Description: Request Active Directory account creation and RBAC access for new Apex Commercial Bank HQ employees.

3. Work type: Choose [System] Service request with approvals (if listed) or [System] Service request.

<img width="1915" height="912" alt="image" src="https://github.com/user-attachments/assets/a75f8eda-7c35-4338-bb28-c14b65d230aa" />

4. Portal group: Check Logins and accounts (or General) and click Add to Space to open the Request form editor.

<img width="1917" height="908" alt="image" src="https://github.com/user-attachments/assets/12a45568-af35-4b31-8c32-4f5b7df3b32b" />

---

### Add Your Custom Fields: 

Once the editor opens, drag these fields from the right-hand sidebar onto your form:

1. Click on Summary in the center form box, change its Display name to Full Name.

2. Click and drag Approvers into the center box underneath Summary.

3. Save Changes: Click Save changes at the bottom.

<img width="1916" height="906" alt="image" src="https://github.com/user-attachments/assets/f43c7e1b-00f0-400a-9793-da8b17f82fba" />

4. Move your mouse to the bottom-left corner of the screen and click Screens.

<img width="1906" height="907" alt="image" src="https://github.com/user-attachments/assets/6807e6ec-cb4d-4031-8239-915141009a54" />

5. Click the small > arrow next to ABISD: Jira Service Management: Request Fulfilment Screen Scheme.

<img width="1917" height="906" alt="image" src="https://github.com/user-attachments/assets/9f204076-c5f5-42a8-acbb-a1ea24a7263d" />

6. Click the first blue link: ABISD: Jira Service Management: Request Fulfilment Create Issue Screen (next to Create issue).

<img width="1917" height="907" alt="image" src="https://github.com/user-attachments/assets/9d0e3370-1596-455b-8cad-3732eecd0dd6" />

7. Scroll to the bottom of the field list that opens, click Select Field, and add Employee ID, Department, and Job Title one by one.

<img width="1900" height="902" alt="image" src="https://github.com/user-attachments/assets/8c53e474-1a97-4361-b5d5-1869f1419cb5" />

---


### Let's Jump Straight Back to the Form Right Now

1. Click Service requests.

<img width="1917" height="887" alt="image" src="https://github.com/user-attachments/assets/cc29112e-0463-4aea-b7f4-d70701153604" />

2. Open Apex Bank Staff Onboarding. Click on your Apex Bank Staff Onboarding request type to open the Request form editor.

<img width="1917" height="907" alt="image" src="https://github.com/user-attachments/assets/579f6d7a-9a4e-4bb3-9c6c-a722401644cb" />

3. Drag Your 3 Fields onto the Form:
	
	• Click the Type to search all fields box in the top-right sidebar and type Employee ID—it will now appear so you can drag it into the center form box.
	
	• Repeat for Department and Job Title.

<img width="1917" height="896" alt="image" src="https://github.com/user-attachments/assets/be0b52cf-9583-444b-8dc0-a87ed2b6a60b" />

4. Mark Required & Save: Toggle Required on for each of those three fields and click the blue Save changes button at the bottom.

<img width="906" height="422" alt="image" src="https://github.com/user-attachments/assets/a217373d-e3c4-4838-82fe-30484745e98b" />

---

### Preview & Capture My Portal Form 

• Click View in Portal at the bottom of the screen to open my live intake form in a new tab and let's capture a screenshot:

<img width="1917" height="908" alt="image" src="https://github.com/user-attachments/assets/92e2f530-aa71-44a6-ab45-9648b1c6fbb1" />

---

### Let's Build Jira Automation Rule (Connecting to BankHQ-DC)

* Click Automation, then click Create rule in the top-right corner:

<img width="1903" height="917" alt="image" src="https://github.com/user-attachments/assets/87055474-d94e-463f-a12e-3088d7d2f6c7" />

* Click the blue Create flow button and select Create from scratch (or Create rule).

### Step 1: Set the Trigger

<img width="1907" height="887" alt="image" src="https://github.com/user-attachments/assets/9bcf528c-beed-4eaa-a492-79bfd835b399" />

1. In the Select a trigger search box, type Approval completed and click it.

<img width="1910" height="910" alt="image" src="https://github.com/user-attachments/assets/6b313039-c5e1-4d2b-9328-8d31f65ca77f" />

2. Under Approval outcome, select Approved and click Next (or Save).

### Step 2: Add Your Condition (Approved Onboarding Only)

1. Click Condition

<img width="1892" height="887" alt="image" src="https://github.com/user-attachments/assets/c7ec9590-d6c5-41fa-97f3-5d847d4ee108" />

2. Select Work item fields condition (or Issue fields condition).

3. Add two quick checks (or start with Request Type):
	
	• Field: Request Type | Condition: equals | Value: Apex Bank Staff Onboarding

<img width="1906" height="905" alt="image" src="https://github.com/user-attachments/assets/ea163aec-777f-4c71-942b-c410c9b4398e" />

4. Click Next (or Save).


### Step 3: Add Action 1 — Move Ticket to In Progress

1. Click the + icon underneath the If request type equals block in the center canvas and select Action on the right panel.

2. Search for and select Transition work item (or Transition issue).

3. Set Destination status to In Progress (this signals your BankHQ-DC PowerShell sync script that the hire is approved and ready to provision), then click Next.

<img width="1887" height="893" alt="image" src="https://github.com/user-attachments/assets/56a2a553-ff9e-48d2-841a-79307410a977" />

### Step 4: Add Action 2 — Create Your 3 Provisioning Subtasks

1. Click the + icon underneath Transition the work item to In Progress and click Action in the right panel.

2. Search for Create sub-tasks:
	
• Using Create sub-tasks: Enter all 3 subtask titles inside that single block and click Next:

   1. Create Active Directory Account & Assign RBAC Security Group
   
   2. Configure Core Banking Application & Enforce MFA
   
   3. Verify Domain Logon on Win10-Client

<img width="1912" height="896" alt="image" src="https://github.com/user-attachments/assets/8520be94-dbca-436b-b993-e9ef0e6b3dc6" />

### Step 5: Name & Save Your Flow

1. Click Untitled flow at the top left of the canvas and rename it to Apex Bank Onboarding - Ready for AD Sync.

<img width="1915" height="897" alt="image" src="https://github.com/user-attachments/assets/6450ef57-f0f8-4b41-9b93-4f98b457a101" />

2. Click the blue Save and enable button in the top-right corner.

<img width="1901" height="907" alt="image" src="https://github.com/user-attachments/assets/de37e904-7b46-4fc5-a2ae-6edf122f03fb" />

---

### Part 1: Generate Your Jira API Token

1. Open Security Settings: Click your profile initials circle (JA) in the very top-right corner of Jira and click Account Settings (or open atlassian.com).

2. Go to Security: Click the Security tab at the top, scroll down to API tokens, and click Create and manage API tokens.

3. Create the Token:
<img width="1917" height="748" alt="image" src="https://github.com/user-attachments/assets/9052bba6-02a5-4043-a11b-33d300181833" />

	• Click Create API token.
	• Enter BankHQ-DC-Agent as the name (and set an expiration date if prompted).
	
<img width="736" height="492" alt="image" src="https://github.com/user-attachments/assets/90405eaf-b4d6-42f0-928e-0e7e10e0d18a" />

• Click Create, then click Copy immediately and paste it into Notepad next to your Jira URL.

<img width="747" height="322" alt="image" src="https://github.com/user-attachments/assets/5c2bed57-e53e-48b5-a548-d49350d7a36b" />

* Click the blue Done button on this Jira pop-up.

<img width="1917" height="768" alt="image" src="https://github.com/user-attachments/assets/3e1bdd1d-4685-40c8-91f0-1775a5cfa2f1" />

---

### Part 2: Copy Your Jira Site URL & Find Your 3 Custom Field IDs

Switch back to your Jira tab and collect these last two items in Notepad:

1. Let's Copy Jira Site URL:
	• At the top of the browser's address bar at the top and copy just the base domain (everything up to .net, for example: https://atlassian.net). Paste it into Notepad.

2. Get Your 3 Custom Field IDs:
	
• Click the Settings gear icon in the top-right corner of Jira > Work items > fields on the left sidebar.

<img width="1917" height="922" alt="Screenshot 2026-12-08 125300" src="https://github.com/user-attachments/assets/266274bf-86b3-430a-8585-20e9865ba424" />

• Click Contexts and default values (the 5th option down in that open dropdown menu, right above View translations) to see the customfield_100XX ID in your browser's address bar

<img width="1885" height="967" alt="image" src="https://github.com/user-attachments/assets/88cbc2a1-2717-4a07-bcbe-1a53a6735f36" />

3. Get the Next Two IDs from the Left Sidebar

1. Click Fields in the left sidebar (under the Fields heading, right above Field schemes).
2. Find Department, click ... > Contexts and default values, and look at the number after customFieldId= in your browser's address bar at the top.

<img width="1885" height="941" alt="image" src="https://github.com/user-attachments/assets/7a0ebdbc-7683-4248-8b4c-5e4315e97ec3" />

3. Click Fields in the left sidebar once more, find Job Title, click ... > Contexts and default values, and look at the number after customFieldId= in your browser's address bar.

<img width="1912" height="943" alt="image" src="https://github.com/user-attachments/assets/433493c0-c17a-48ae-8450-6dc48df3a364" />

---

## Turn on VM

1. Let's Resume BankHQ-DC VM in VirtualBox.

##  Hybrid Network Configuration & Live Connection Verification

Originally, `BankHQ-DC` operated strictly on an isolated VirtualBox **Internal Network (`192.168.1.10`)** for Active Directory Domain Services. When we first launched the PowerShell integration script, it threw a DNS resolution error (`The remote name could not be resolved: 'nolimitswebsoc.atlassian.net'`) because the Domain Controller had no outbound path to Atlassian Cloud.

### Step 1: Dual-NIC VirtualBox Network Setup
To connect `BankHQ-DC` to Jira Cloud without breaking internal domain routing or exposing inbound ports:
1. Opened **Devices > Network > Network Settings...** on the running `BankHQ-DC` VM.
2. Kept **Adapter 1 (`Ethernet` — `192.168.1.10`)** on **Internal Network** for Active Directory and `Win10-Client` domain traffic.
3. Enabled **Adapter 2 (`Ethernet 2`)** and attached it to **NAT**, assigning an outbound interface IP of **`10.0.3.15`**.

<img width="977" height="647" alt="image" src="https://github.com/user-attachments/assets/8a4adaba-5e17-4102-9aa6-74b8d1c10079" />

### Step 2: DNS Forwarding & HTTPS Connectivity Validation
Because `BankHQ-DC` acts as its own internal DNS server, we added an external DNS forwarder and verified outbound TLS/HTTPS (TCP port 443) connectivity to Jira Cloud:

```
# 1. Verify Dual-NIC IP assignment (Internal AD + External NAT)
Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress

# 2. Forward external DNS lookups to Google Public DNS
Add-DnsServerForwarder -IPAddress "8.8.8.8"

# 3. Validate HTTPS connectivity to Atlassian Cloud
Test-NetConnection -ComputerName "nolimitswebsoc.atlassian.net" -Port 443
```

<img width="978" height="512" alt="Screenshot 2026-12-08 142312" src="https://github.com/user-attachments/assets/e3d6d931-54e9-4d7d-adc0-7bf5a393e18a" />

### Verification Output:

• InterfaceAlias : Ethernet 2 (10.0.3.15)
• RemoteAddress  : 13.227.180.4 | RemotePort : 443
• TcpTestSucceeded : True


Step 3: Launching the Live Jira-to-AD Sync Agent

With outbound HTTPS verified, we bypassed the process-level PowerShell execution policy and launched C:\Scripts\Start-JiraADSync.ps1:

```
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
C:\Scripts\Start-JiraADSync.ps1
```

<img width="1203" height="650" alt="Screenshot 2026-12-08 143207" src="https://github.com/user-attachments/assets/d00664a0-2718-4393-9d57-564974944306" />

---

## PowerShell Provisioning Script (`scripts/Start-JiraADSync.ps1`)

1. Resume your BankHQ-DC VM in VirtualBox.

2. Open PowerShell ISE (or Notepad) as Administrator on BankHQ-DC, paste this script, and save it as C:\Scripts\Start-JiraADSync.ps1:

<img width="1277" height="816" alt="Screenshot 2026-12-08 161027" src="https://github.com/user-attachments/assets/9f59b4f8-2a9b-4096-bb8f-1fb826fe59fe" />

### Complete Script (`Start-JiraADSync.ps1`)

```
<#
.SYNOPSIS
    Live Integration Agent connecting Jira Service Management Cloud
    to BankHQ-DC Active Directory (Apex Commercial Bank HQ).
.DESCRIPTION
    Polls Jira Service Management every 15 seconds for approved 'Apex Bank Staff Onboarding'
    tickets in 'In Progress' status, provisions the employee in Active Directory with
    standardized attributes and RBAC group membership, and posts an audit comment back to Jira.
#>

Import-Module ActiveDirectory

# --- CONFIGURATION ---
$JiraBaseUrl  = "https://atlassian.net"
$JiraEmail    = "nolimitsweb.soc@yahoo.com"
$JiraApiToken = "**************************************************************************************".Trim()
$ProjectKey   = "ABISD"
# ---------------------

# Enforce TLS 1.2 for Atlassian Cloud HTTPS connections
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$AuthBytes  = [System.Text.Encoding]::ASCII.GetBytes("${JiraEmail}:${JiraApiToken}")
$AuthHeader = @{
    "Authorization" = "Basic " + [Convert]::ToBase64String($AuthBytes)
    "Content-Type"  = "application/json"
}

Write-Host "Connecting to Jira Cloud ($JiraBaseUrl) and discovering custom field IDs..." -ForegroundColor Cyan

# Auto-discover custom field IDs by display name
$AllFields       = Invoke-RestMethod -Uri "$JiraBaseUrl/rest/api/3/field" -Headers $AuthHeader -Method Get
$FieldEmployeeID = ($AllFields | Where-Object { $_.name -eq "Employee ID" }).id
$FieldDepartment = ($AllFields | Where-Object { $_.name -eq "Department" }).id
$FieldJobTitle   = ($AllFields | Where-Object { $_.name -eq "Job Title" }).id

Write-Host "[VERIFIED FIELDS] Employee ID: $FieldEmployeeID | Department: $FieldDepartment | Job Title: $FieldJobTitle" -ForegroundColor Green

# Ensure all 8 Departmental RBAC Security Groups exist in BankHQ-DC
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

while (\$true) {
    try {
        \$Result = Invoke-RestMethod -Uri SearchUri -Headers AuthHeader -Method Get

        foreach (Issue in Result.issues) {
            # Skip if already provisioned or if Employee ID is blank (e.g., subtasks)
            if (\$Issue.fields.labels -contains "AD_Provisioned") { continue }
            if (-not Issue.fields.FieldEmployeeID) { continue }

            TicketKey = Issue.key
            FullName = Issue.fields.summary.Trim()
            EmployeeID = Issue.fields.\(FieldEmployeeID.Trim()\)Department = Issue.fields.FieldDepartment.value
            \$JobTitle   = Issue.fields.FieldJobTitle.value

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
                -Name \$FullName `
                -GivenName $FirstName `
                -Surname \$LastName `
                -SamAccountName $SamAccountName `
                -UserPrincipalName "\(SamAccountName@\)Domain" `
                -EmployeeID $EmployeeID `
                -Department \$Department `
                -Title $JobTitle `
                -Company "Apex Commercial Bank HQ" `
                -Path $TargetOU `
                -AccountPassword \$TempPassword `
                -ChangePasswordAtLogon $true `
                -Enabled \$true

            Add-ADGroupMember -Identity SecurityGroup -Members SamAccountName
            Write-Host "[AD PROVISIONED] \$SamAccountName created in \(TargetOU & added to\)SecurityGroup" -ForegroundColor Green

            # 3. Post Audit Confirmation Comment Back to Jira Ticket
            \$CommentText = "Active Directory Provisioning Complete on BankHQ-DC:`n- Username: $SamAccountName@$Domain`n- Employee ID: \$EmployeeID`n- Target OU: $TargetOU`n- RBAC Security Group: \$SecurityGroup"
            \$CommentPayload = @{
                body = @{
                    type    = "doc"
                    version = 1
                    content = @(
                        @{
                            type    = "paragraph"
                            content = @( @{ type = "text"; text = \$CommentText } )
                        }
                    )
                }
            } | ConvertTo-Json -Depth 6

            Invoke-RestMethod -Uri "JiraBaseUrl/rest/api/3/issue/TicketKey/comment" -Headers AuthHeader -Method Post -Body CommentPayload | Out-Null

            # 4. Tag Ticket as Provisioned so it never runs twice
            \$LabelPayload = @{ update = @{ labels = @( @{ add = "AD_Provisioned" } ) } } | ConvertTo-Json -Depth 4
            Invoke-RestMethod -Uri "JiraBaseUrl/rest/api/3/issue/TicketKey" -Headers AuthHeader -Method Put -Body LabelPayload | Out-Null

            Write-Host "[JIRA UPDATED] Audit comment & 'AD_Provisioned' label posted to \$TicketKey" -ForegroundColor Cyan
        }
    } catch {
        Write-Warning "Sync check warning: \$_"
    }

    Start-Sleep -Seconds 15
}
```

### How to Test Your Live Integration End-to-End

1. Start the Script on BankHQ-DC: Run C:\Scripts\Start-JiraADSync.ps1 in PowerShell (as Administrator) and verify it prints [VERIFIED FIELDS] Employee ID: customfield_10058....

2. Submit a Test Hire in Jira: Open your Help Center portal, submit Apex Bank Staff Onboarding for Toluwalase Adeyemi (BNK0501, IT_Cybersecurity, Core Banking & Security Engineer), and choose yourself (Joseph Atoyebi) as Approver.

<img width="1277" height="816" alt="Screenshot 2026-12-08 161027" src="https://github.com/user-attachments/assets/9f59b4f8-2a9b-4096-bb8f-1fb826fe59fe" />

3. Approve & Watch It Sync: Open the ticket in Jira, click Approve, and within 15 seconds watch your BankHQ-DC PowerShell window create toluwalase.adeyemi in Active Directory and post the green checkmark audit comment back onto the ticket!

<img width="1900" height="898" alt="Screenshot 2026-12-08 161205" src="https://github.com/user-attachments/assets/71ca7c58-ba50-4350-a0ce-5e1a5d6cb276" />

---

## End-to-End Automated Onboarding Test (BNK0501)


### Step 1: Submit a New Hire in Your Jira Portal

1. Open your Jira Help Center portal (https://atlassian.net).
2. Click Apex Bank IT Service Desk > Logins and Accounts > Apex Bank Staff Onboarding.
3. Enter your first new hire after BNK0500:
	• Approvers: Select yourself (Joseph Atoyebi)
	• Full Name: Toluwalase Adeyemi
	• Employee ID: BNK0501
	• Department: IT_Cybersecurity
	• Job Title: Core Banking & Security Engineer

<img width="1913" height="897" alt="image" src="https://github.com/user-attachments/assets/c4d79577-5527-4f26-8941-35462b2d0dbb" />

4. Click Send (or Create).

### Step 2: Approve the Request (ABISD-1)

1. Switch to your Jira Service Management agent view (https://atlassian.net) and open the new ticket (ABISD-1).
2. Click Approve on the ticket.
3. Your Jira Automation flow will immediately create your 3 IT provisioning subtasks and move the ticket status to In Progress.

### Step 3: Watch BankHQ-DC Provision the User Automatically

1. Switch back to your BankHQ-DC VirtualBox window within 15 seconds.
2. Watch the PowerShell console print:
	• [APPROVED TICKET DETECTED] ABISD-1 | Toluwalase Adeyemi (BNK0501)
	• [AD PROVISIONED] toluwalase.adeyemi created in OU=IT_Cybersecurity...
	• [JIRA UPDATED] Audit comment & 'AD_Provisioned' label posted to ABISD-1

---

## Submit and approve Chinedu Okafor (BNK0502)

### Step 1: Submit a Second Test Hire (BNK0502) in Your Jira Portal

1. Open your Jira Help Center portal (https://atlassian.net).

2. Click Apex Bank IT Service Desk > Logins and Accounts > Apex Bank Staff Onboarding.

3. Pick a different department and role to test multi-OU routing (for example, Treasury & Markets):
	
	• Approvers: Select yourself (Joseph Atoyebi)
	• Full Name: Chinedu Okafor
	• Employee ID: BNK0502
	• Department: Treasury_Markets
	• Job Title: Treasury & FX Analyst

<img width="1893" height="896" alt="Screenshot 2026-12-08 162437" src="https://github.com/user-attachments/assets/b32237a7-c75a-48e4-8b50-c823562feeba" />

4. Click Send (or Create).

### Step 2: Approve Ticket ABISD-2

1. Click View work item (or open ABISD-2 in your Jira agent view).

2. Click the green Approve button—this time it will appear immediately!

3. Your Jira Automation flow will instantly transition ABISD-2 to In Progress and create the 3 IT provisioning subtasks.

### Step 3: Watch BankHQ-DC Provision BNK0502 Automatically

1. Switch to your BankHQ-DC PowerShell window (or wait 15 seconds while viewing ABISD-2).

2. Start-JiraADSync.ps1 will automatically detect ABISD-2, create chinedu.okafor inside OU=Treasury_Markets,OU=BankHQ_Staff,DC=corp,DC=local, assign GRP_Treasury_Markets, and post the audit confirmation comment back onto ABISD-2!

<img width="1282" height="816" alt="Screenshot 2026-12-08 162623" src="https://github.com/user-attachments/assets/e7a27f52-95b1-4f42-a428-e462ac49ba8b" />

---

## Key Takeaways & Skills Demonstrated

### Key Takeaways

* **Zero-Touch Identity Provisioning:** Replaced manual IT account creation with an automated pipeline that turns an approved Jira Service Management ticket into a live Active Directory account within 15 seconds.

* **Zero-Trust Hybrid Connectivity:** Connected Atlassian Cloud (`nolimitswebsoc.atlassian.net`) to an on-premises Domain Controller (`BankHQ-DC`) behind NAT using outbound HTTPS polling (TCP 443), eliminating the need for inbound firewall rules or port forwarding.

* **Policy-Driven Access Governance:** Enforced standardized naming (`firstname.lastname`), sequential employee IDs (`BNK0501+`), departmental OU placement, RBAC security group assignment (`GRP_<Department>`), and mandatory first-logon password resets across a 502-staff banking directory.

* **Closed-Loop Compliance & Idempotency:** Built bidirectional API feedback where `BankHQ-DC` posts timestamped provisioning logs back onto the Jira ticket and applies an `AD_Provisioned` tag to prevent duplicate execution.

---

### Skills Demonstrated

* **Identity & Access Management (IAM):** Active Directory Domain Services (AD DS), Organizational Unit (OU) design, Role-Based Access Control (RBAC), user lifecycle automation (Joiner workflow), and Segregation of Duties (SoD) approval controls.

* **IT Service Management (ITSM):** Jira Service Management (JSM) portal design, custom schema mapping, approval workflow configuration, and no-code Jira Automation rules.

* **PowerShell & REST API Integration:** Windows PowerShell scripting (`ActiveDirectory` module, `Invoke-RestMethod`), Atlassian REST API v3 authentication (Basic Auth + API Tokens over TLS 1.2), JSON payload parsing, and dynamic field discovery.

* **Hybrid Networking & Virtualization:** Dual-NIC VirtualBox network segmentation (Internal AD network + NAT outbound gateway), Windows Server DNS forwarder configuration, and snapshot-based lab state management.

* **Security & Troubleshooting:** Secrets hygiene (API token rotation and sanitization), JQL query debugging, and end-to-end audit logging.
