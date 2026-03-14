# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Static HTML/CSS portfolio website architected for high availability and automated deployment. The site is hosted on **AWS S3** with **CloudFront** as the CDN, provisioned entirely through **Terraform**, and integrated with **GitHub Actions** for continuous delivery.



## Previewing Locally

Open `index.html` directly in a browser, or serve it with any static file server:

```bash
python3 -m http.server 8080
# then visit http://localhost:8080
```

## Deployment (Nginx on Ubuntu)

```bash
sudo apt update && sudo apt install nginx -y
sudo cp -r . /var/www/html/
sudo systemctl restart nginx
# Site accessible at http://<public-ip>
```

## DMI Ownership Proof Requirement

Before deploying, students must edit the footer in `index.html` to add their identity. The original line to locate:

```html
<p>Crafted with <span>cloud</span> excellence by Pravin Mishra</p>
```

Add below it:

```html
<p><strong>Deployed by:</strong> DMI Cohort X | Your Name | Group Y | Week 1 | DD-MM-YYYY</p>
```

This proof must be visible in the browser screenshot submitted as assignment proof.

## Architecture

### ### Application (Static Site)
- index.html — Single-page portfolio structure featuring anchor-based navigation (About, Services, Courses, etc.).
- style.css — Comprehensive stylesheet (~1145 lines) utilizing a mobile-first responsive design.
- images/ — Centralized directory for all static assets including logos, profile images, and backgrounds.
- Pure HTML5 + CSS3 — Native implementation with zero JavaScript and no build/compilation step.

External dependencies (CDN only, no local install needed):
- Font Awesome 6.5.0 for icons
- Some course card images load directly from Udemy CDN URLs

## Conventions & Guardrails
- No JavaScript Allowed — The project must remain strictly HTML/CSS. Do not suggest or implement scripts.
- Mobile-First CSS — All styling changes must prioritize mobile layouts first, using defined breakpoints (600px, 768px, 900px).
- Asset Management — All images and media must be stored within the `images/` directory.
- IaC Integrity — All infrastructure changes **must** go through Terraform; never modify AWS resources manually.
- OIDC Auth — GitHub Actions must use OIDC for security; do not store or use static AWS access keys.

## ## Safety & Automation Skills
- `/tf-plan` — Run terraform plan and perform risk analysis.
- `/tf-apply` — Execute infrastructure changes and verify deployment.
- `/deploy` — Synchronize local assets to S3 and invalidate CloudFront cache.
- `/infra-audit` — Conduct security, cost, and drift audits.
