BEGIN;

-- 1. Profiles
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Properties
CREATE TABLE public.properties (
    property_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID REFERENCES public.profiles(id) ON DELETE RESTRICT,
    address TEXT NOT NULL,
    city TEXT NOT NULL,
    state CHAR(2) NOT NULL,
    zip_code TEXT NOT NULL,
    price NUMERIC(12,2) NOT NULL CHECK (price > 0),
    bedrooms INTEGER NOT NULL CHECK (bedrooms >= 0),
    bathrooms NUMERIC(3,1) NOT NULL CHECK (bathrooms >= 0),
    square_feet INTEGER NOT NULL CHECK (square_feet > 0),
    amenities TEXT[] NOT NULL DEFAULT '{}',
    is_approved BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Sponsors
CREATE TABLE public.sponsors (
    sponsor_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_name TEXT NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4. Property Sponsors
CREATE TABLE public.property_sponsors (
    property_id UUID REFERENCES public.properties(property_id)
        ON DELETE CASCADE,
    sponsor_id UUID REFERENCES public.sponsors(sponsor_id)
        ON DELETE CASCADE,
    PRIMARY KEY (property_id, sponsor_id)
);

-- 5. Inquiries
CREATE TABLE public.inquiries (
    inquiry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    property_id UUID NOT NULL REFERENCES public.properties(property_id)
        ON DELETE RESTRICT,
    user_id UUID NOT NULL REFERENCES public.profiles(id)
        ON DELETE RESTRICT,
    message TEXT NOT NULL CHECK (char_length(message) BETWEEN 1 AND 2000),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Enable Row-Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.properties ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sponsors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.property_sponsors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inquiries ENABLE ROW LEVEL SECURITY;

-- Restrict database permissions
REVOKE ALL ON public.profiles, public.properties,
    public.sponsors, public.property_sponsors,
    public.inquiries FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.properties, public.sponsors,
    public.property_sponsors TO anon, authenticated;

GRANT SELECT, INSERT ON public.profiles TO authenticated;
GRANT UPDATE (full_name) ON public.profiles TO authenticated;

GRANT INSERT ON public.properties TO authenticated;
GRANT UPDATE (address, city, state, zip_code, price,
    bedrooms, bathrooms, square_feet, amenities)
    ON public.properties TO authenticated;

GRANT SELECT, INSERT ON public.inquiries TO authenticated;

GRANT ALL ON public.profiles, public.properties,
    public.sponsors, public.property_sponsors,
    public.inquiries TO service_role;

-- Public can view approved properties
CREATE POLICY "Public approved properties"
ON public.properties FOR SELECT
TO anon, authenticated
USING (is_approved = true);

-- Owners can view their own properties
CREATE POLICY "Owners view own properties"
ON public.properties FOR SELECT
TO authenticated
USING (auth.uid() = owner_id);

-- Owners can create unapproved properties
CREATE POLICY "Owners create properties"
ON public.properties FOR INSERT
TO authenticated
WITH CHECK (
    auth.uid() = owner_id
    AND is_approved = false
);

-- Owners can update their own unapproved properties
CREATE POLICY "Owners update properties"
ON public.properties FOR UPDATE
TO authenticated
USING (
    auth.uid() = owner_id
    AND is_approved = false
)
WITH CHECK (
    auth.uid() = owner_id
    AND is_approved = false
);

-- Public can view active sponsors
CREATE POLICY "Public active sponsors"
ON public.sponsors FOR SELECT
TO anon, authenticated
USING (is_active = true);

-- Public can view approved property sponsor links
CREATE POLICY "Public sponsor links"
ON public.property_sponsors FOR SELECT
TO anon, authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.properties p
        WHERE p.property_id = property_sponsors.property_id
        AND p.is_approved = true
    )
    AND EXISTS (
        SELECT 1 FROM public.sponsors s
        WHERE s.sponsor_id = property_sponsors.sponsor_id
        AND s.is_active = true
    )
);

-- Users can view their own profile
CREATE POLICY "Users view own profile"
ON public.profiles FOR SELECT
TO authenticated
USING (auth.uid() = id);

-- Users can create their own profile
CREATE POLICY "Users create own profile"
ON public.profiles FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users update own profile"
ON public.profiles FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- Users can submit inquiries for approved properties
CREATE POLICY "Users create inquiries"
ON public.inquiries FOR INSERT
TO authenticated
WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
        SELECT 1 FROM public.properties p
        WHERE p.property_id = inquiries.property_id
        AND p.is_approved = true
    )
);

-- Users can view their own inquiries
CREATE POLICY "Users view own inquiries"
ON public.inquiries FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

COMMIT;