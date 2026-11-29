-- Test 1: Verify RLS is enabled on all five tables
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN (
    'properties',
    'sponsors',
    'property_sponsors',
    'profiles',
    'inquiries'
);

-- Test 2: Test anonymous user access
BEGIN;

SET LOCAL ROLE anon;

SELECT address, is_approved
FROM public.properties;

SELECT business_name, is_active
FROM public.sponsors;

-- Test 3: Unapproved properties must be hidden
SELECT COUNT(*) AS hidden_property_count
FROM public.properties
WHERE is_approved = false;

-- Test 4: Inactive sponsors must be hidden
SELECT COUNT(*) AS hidden_sponsor_count
FROM public.sponsors
WHERE is_active = false;

ROLLBACK;