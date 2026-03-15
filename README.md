
---

# 🛡️ Ultimate Agentic DevOps with Claude Code

## **Overview**

This project demonstrates a **Production-Ready Governance Framework** for managing multi-cloud infrastructure using Agentic AI (Claude Code). As a Senior Technical Support Engineer specializing in Microsoft Azure architectures and AWS, I developed this repository to solve a critical challenge in the evolution of DevOps: **How do we grant AI agents autonomy without risking production stability?** This is extrated from the DMI project.

By engineering custom lifecycle hooks, this project implements a "Zero-Trust" execution environment that prevents AI-driven "hallucinations" from causing catastrophic infrastructure loss.

---

## **🏗️ Infrastructure Architecture**

The project automates the deployment of a secure, scalable web architecture on **AWS**, mirroring the enterprise-grade solutions I manage for Microsoft customers.

* **S3 & CloudFront:** Static site hosting secured via Origin Access Control (OAC).
* **Terraform (IaC):** Modular infrastructure-as-code designed for consistent deployments.
* 
**Multi-Cloud Ready:** While implemented on AWS, the architecture follows the same rigorous standards used in my Azure Network Engineer Associate (AZ-700) and Solutions Architect (AZ-305) workflows.



---

## **🛡️ Agentic Governance: The Triple-Layer Shield**

To mitigate the risk of an AI agent accidentally deleting production environments, I implemented a three-tier hook system:

### **1. The Intent Guard (`UserPromptSubmit`)**

* **Layer:** The "Mind".
* **Function:** Intercepts raw user prompts. If destructive intent (e.g., "nuke environment," "delete all") is detected, the process is killed before the AI selects a tool.

### **2. The Execution Firewall (`PreToolUse`)**

* **Layer:** The "Hand".
* **Function:** A shell-level gatekeeper that monitors CLI strings. It physically blocks high-risk commands like `terraform destroy` or `-auto-approve` flags, even if the AI tries to execute them.

### **3. The Audit Trail (`PostToolUse`)**

* **Layer:** The "Memory".
* **Function:** Automatically logs every successful or failed tool execution to an immutable `deploy.log` with UTC timestamps for forensic compliance and accountability.

---

## **🛠️ Technical Implementation & Lessons Learned**

* **Refactoring for Resilience:** Moved from complex JSON parsing (which caused initial hook failures) to robust string matching using `grep` to ensure the safety layer is dependency-free and fail-safe.
* **Lifecycle Management:** Leveraged the **Bash** matcher for tool hooks to provide precise auditing of CLI commands without adding overhead to internal AI reasoning.

