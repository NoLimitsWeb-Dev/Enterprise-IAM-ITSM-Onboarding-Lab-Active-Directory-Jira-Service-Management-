# Apex Commercial Bank HQ — Enterprise IAM & ITSM Onboarding Lab (Active Directory + Jira Service Management)

An end-to-end Identity and Access Management (IAM) and IT Service Management (ITSM) home lab simulating **Apex Commercial Bank HQ (`BankHQ-DC`)** with **500 active employees (`BNK0001`–`BNK0500`)** [0.1.4]. This project integrates an existing **Windows Server 2022 Active Directory Domain Controller** on VirtualBox with **Jira Service Management (JSM)** to enforce role-based access control (RBAC), manager approval gates, and automated PowerShell user provisioning.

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

In regulated banking environments like **Apex Commercial Bank HQ**, granting system access requires strict audit trails, least-privilege enforcement, and documented management sign-off [0.1.4]. This lab eliminates manual onboarding bottlenecks by connecting a Jira Service Management intake portal directly to a live 500-user Active Directory environment (`BNK0001` through `BNK0500`) [0.1.4].

### Key Objectives
* **Integrate Live Enterprise Scale:** Connect an existing 500-staff Windows Server 2022 Domain Controller (`BankHQ-DC`) across 8 core banking departments to an ITSM ticketing workflow without rebuilding infrastructure [0.1.4].
* **Enforce Compliance Controls:** Require Line Manager approval before unlocking IT provisioning tasks.
* **Standardize Provisioning:** Generate ready-to-run PowerShell commands using Jira Smart Values that automatically assign the next sequential Employee ID (`BNK0501+`), target Department OU, Job Title, and RBAC Security Group [0.1.4].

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

3. Name and save your snapshot. Enter Before-Jira-Onboarding-Lab as the snapshot name, add a brief description like "Clean 500-staff AD baseline prior to Jira PowerShell provisioning tests", and click OK.

<img width="1271" height="820" alt="image" src="https://github.com/user-attachments/assets/35e78d5a-ef38-47ea-b8b9-b8ce6e821e21" />

• Baseline Protection: Created a pre-deployment snapshot (Before-Jira-Onboarding-Lab) on BankHQ-DC inside VirtualBox before running any provisioning scripts.

• Instant Rollback: Allows immediate restoration to the exact 500-staff state after testing and capturing documentation screenshots without consuming an extra 30+ GB of disk space.

<img width="1270" height="821" alt="image" src="https://github.com/user-attachments/assets/8c94115e-06fc-4eb2-86fa-dfeeec5cca53" />

---

## Active Directory Structure (Apex Commercial Bank HQ)

The directory houses 500 staff members (BNK0001–BNK0500) structured across 8 core banking departments. User accounts follow the standardized firstname.lastname SamAccountName convention.

## Departmental Distribution & RBAC Mapping

```

|  Department (Department / OU)  |  Staff Count  |  Standard Job Title (Title)  |  RBAC Security Group  |  Permissions & GPO Baseline  |
|  :---  |  :---  |  :---  |  :---  |  :---  |
Corporate_Banking
	63	Corporate Relationship Manager	GRP_Corporate_Banking	Corporate CRM & commercial lending portal access; VPN enabled
Treasury_Markets
	63	Treasury & FX Analyst	GRP_Treasury_Markets	FX trading & liquidity terminal access; strict session timeout
Risk_Compliance
	63	AML & Risk Compliance Officer	GRP_Risk_Compliance	Read-only AML monitoring & audit log access; compliance reporting
IT_Cybersecurity
	63	Core Banking & Security Engineer	GRP_IT_Cybersecurity	Delegated admin rights for Bank_Users OU & security tooling
Finance_Accounting
	62	Financial Control Specialist	GRP_Finance_Accounting	ERP & general ledger access; restricted financial file shares
Operations_Settlement
	62	Payment & SWIFT Settlement Officer	GRP_Operations_Settlement	SWIFT & interbank settlement portal; USB storage blocked via GPO
Human_Resources
	62	HR & Talent Partner	GRP_Human_Resources	HRIS access; authorized to submit JSM onboarding/offboarding tickets
Retail_Banking
	62	Retail Banking Officer	GRP_Retail_Banking	Core branch teller system; 3-minute idle screen lock via GPO
Total Active Staff
	500	8 Standardized Roles	8 RBAC Groups	Company: Apex Commercial Bank HQ

```
