# Lab 5 - Configuration and Security

## Environment Configuration

The project uses Supabase and Next.js for database
storage and server-side API access.

Environment variables:

- NEXT_PUBLIC_SUPABASE_URL
- NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
- SUPABASE_SERVICE_ROLE_KEY

Actual configuration values are stored in .env.local.
The .env.example file contains empty placeholders.

## Security

- The .env.local file is ignored by Git.
- RLS is enabled on all five database tables.
- Public users can only access approved listings
  and active sponsors.
- The POST route requires authentication.
- Zod is used to validate property information.
- Service-role credentials are not used in public routes.

## Verification

The Git ignore test confirmed that .env.local is protected.
Unauthorized POST requests returned 401.
The website successfully loaded four approved properties.
The production build completed successfully.

The secret scan and Git history check returned no matching secret keys. The .env.local file is ignored by Git.