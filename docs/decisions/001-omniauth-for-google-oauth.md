# ADR 001: OmniAuth for Google OAuth

## Status
Accepted

## Context
We need Google OAuth ("Sign in with Google") for authentication. OAuth 2.0 involves token exchange, redirect handling, and security considerations that are error-prone to implement manually.

## Decision
Use the `omniauth`, `omniauth-google-oauth2`, and `omniauth-rails_csrf_protection` gems.

## Rationale
- **Security-critical**: OAuth handles authentication with external providers. Manual implementation risks token leakage, CSRF, or incorrect state handling.
- **Well-maintained**: OmniAuth is widely used, actively maintained, and follows OAuth 2.0 spec.
- **Minimal-gems policy exception**: Our policy allows gems for "security-critical operations (e.g., encryption, OAuth)".
- **Reimplementation cost**: Manual OAuth would require 500+ lines and ongoing maintenance for spec changes.

## Consequences
- Dependency on OmniAuth ecosystem
- Must keep gems updated for security patches
