-- =====================================================
-- Conquista Salud - Database Schema (Sprint 0)
-- =====================================================
-- Description: Complete database schema for MVP
-- Features: PostGIS spatial data, RLS policies, centroid-based disputes
-- Version: 0.1.0
-- =====================================================

-- Enable PostGIS extension for geospatial operations
CREATE EXTENSION IF NOT EXISTS postgis;

-- Verify PostGIS installation
-- Run after execution: SELECT PostGIS_version();

-- =====================================================
-- TABLE: users
-- =====================================================
-- Extends Supabase auth.users with additional profile data
-- Note: auth.users is managed by Supabase Auth automatically

CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  full_name TEXT,
  avatar_url TEXT,
  total_area_conquered DECIMAL(10, 2) DEFAULT 0.0,
  ranking_points INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for fast username lookups
CREATE INDEX IF NOT EXISTS idx_users_username ON public.users(username);

-- Index for ranking queries
CREATE INDEX IF NOT EXISTS idx_users_ranking ON public.users(ranking_points DESC);

COMMENT ON TABLE public.users IS 'User profiles with gamification metrics';
COMMENT ON COLUMN public.users.total_area_conquered IS 'Total area in square meters conquered by user';
COMMENT ON COLUMN public.users.ranking_points IS 'Gamification points for leaderboard';

-- =====================================================
-- TABLE: zones
-- =====================================================
-- Stores territorial zones with PostGIS geometry

CREATE TABLE IF NOT EXISTS public.zones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  
  -- PostGIS geometry column (POLYGON with SRID 4326 - WGS84)
  geometry GEOMETRY(POLYGON, 4326) NOT NULL,
  
  -- Computed area in square meters
  area_sqm DECIMAL(12, 2) GENERATED ALWAYS AS (
    ST_Area(geometry::geography)
  ) STORED,
  
  -- Zone status
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'disputed', 'conquered', 'abandoned')),
  
  -- Dispute tracking
  disputed_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  dispute_started_at TIMESTAMPTZ,
  
  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Validation: Geometry must be valid
  CONSTRAINT valid_geometry CHECK (ST_IsValid(geometry))
);

-- =====================================================
-- SPATIAL INDEX (CRITICAL for performance)
-- =====================================================
-- GIST index enables fast spatial queries (ST_Contains, ST_Intersects, etc.)
CREATE INDEX IF NOT EXISTS idx_zones_geometry ON public.zones USING GIST(geometry);

-- Additional indexes for common queries
CREATE INDEX IF NOT EXISTS idx_zones_user_id ON public.zones(user_id);
CREATE INDEX IF NOT EXISTS idx_zones_status ON public.zones(status);
CREATE INDEX IF NOT EXISTS idx_zones_created_at ON public.zones(created_at DESC);

COMMENT ON TABLE public.zones IS 'Territorial zones with PostGIS geometry';
COMMENT ON COLUMN public.zones.geometry IS 'POLYGON geometry in WGS84 (SRID 4326)';
COMMENT ON COLUMN public.zones.area_sqm IS 'Auto-calculated area in square meters';
COMMENT ON COLUMN public.zones.status IS 'Zone lifecycle: active, disputed, conquered, abandoned';

-- =====================================================
-- FUNCTION: Update updated_at timestamp
-- =====================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for users table
CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON public.users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Trigger for zones table
CREATE TRIGGER update_zones_updated_at
  BEFORE UPDATE ON public.zones
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- FUNCTION: Check zone dispute (Centroid Rule)
-- =====================================================
-- Implements the simplified dispute logic:
-- A zone can be disputed if the retador's polygon CONTAINS 
-- the CENTROID of the existing zone

CREATE OR REPLACE FUNCTION check_zone_dispute(
  retador_geometry GEOMETRY,
  zona_existente_id UUID
)
RETURNS BOOLEAN AS $$
DECLARE
  zona_centroid GEOMETRY;
  contains_centroid BOOLEAN;
BEGIN
  -- Get centroid of existing zone
  SELECT ST_Centroid(geometry) INTO zona_centroid
  FROM public.zones
  WHERE id = zona_existente_id;
  
  -- Check if retador geometry contains the centroid
  contains_centroid := ST_Contains(retador_geometry, zona_centroid);
  
  RETURN contains_centroid;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION check_zone_dispute IS 'Centroid-based dispute detection: returns true if retador polygon contains existing zone centroid';

-- =====================================================
-- FUNCTION: Get zones that would be disputed by new zone
-- =====================================================
CREATE OR REPLACE FUNCTION get_disputed_zones(
  new_geometry GEOMETRY,
  exclude_user_id UUID DEFAULT NULL
)
RETURNS TABLE(zone_id UUID, zone_name TEXT, owner_id UUID) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    z.id AS zone_id,
    z.name AS zone_name,
    z.user_id AS owner_id
  FROM public.zones z
  WHERE 
    z.status = 'active'
    AND (exclude_user_id IS NULL OR z.user_id != exclude_user_id)
    AND ST_Contains(new_geometry, ST_Centroid(z.geometry));
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_disputed_zones IS 'Returns all zones that would be disputed by a new geometry';

-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =====================================================

-- Enable RLS on users table
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Enable RLS on zones table
ALTER TABLE public.zones ENABLE ROW LEVEL SECURITY;

-- -----------------------------------------------------
-- USERS TABLE POLICIES
-- -----------------------------------------------------

-- Policy: Users can view all profiles
CREATE POLICY "Users can view all profiles"
  ON public.users
  FOR SELECT
  TO authenticated
  USING (true);

-- Policy: Users can insert their own profile
CREATE POLICY "Users can insert own profile"
  ON public.users
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON public.users
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- -----------------------------------------------------
-- ZONES TABLE POLICIES
-- -----------------------------------------------------

-- Policy: All authenticated users can view all zones
-- (Required for dispute detection and map visualization)
CREATE POLICY "All users can view zones"
  ON public.zones
  FOR SELECT
  TO authenticated
  USING (true);

-- Policy: Users can only create zones for themselves
CREATE POLICY "Users can create own zones"
  ON public.zones
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can only update their own zones
CREATE POLICY "Users can update own zones"
  ON public.zones
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can only delete their own zones
CREATE POLICY "Users can delete own zones"
  ON public.zones
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================
-- Run these after schema creation to verify setup:

-- 1. Verify PostGIS is installed
-- SELECT PostGIS_version();

-- 2. Verify tables exist
-- SELECT table_name FROM information_schema.tables 
-- WHERE table_schema = 'public' AND table_name IN ('users', 'zones');

-- 3. Verify GIST spatial index
-- SELECT indexname, indexdef FROM pg_indexes 
-- WHERE tablename = 'zones' AND indexdef LIKE '%USING gist%';

-- 4. Verify RLS is enabled
-- SELECT tablename, rowsecurity FROM pg_tables 
-- WHERE schemaname = 'public' AND tablename IN ('users', 'zones');

-- 5. List all policies
-- SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
-- FROM pg_policies 
-- WHERE tablename IN ('users', 'zones');

-- =====================================================
-- END OF SCHEMA
-- =====================================================
