-- =====================================================
-- Conquista Salud - Seed Data (Test Data)
-- =====================================================
-- Description: Sample data for development and testing
-- WARNING: Use only in development environment
-- =====================================================

-- =====================================================
-- TEST USERS
-- =====================================================
-- Note: In production, users are created via Supabase Auth
-- This is for testing with existing auth.users IDs

-- Insert test user profiles
-- Replace UUIDs with actual auth.users IDs from your Supabase Auth dashboard

INSERT INTO public.users (id, username, full_name, ranking_points) VALUES
  ('00000000-0000-0000-0000-000000000001', 'test_user_1', 'Juan Pérez', 100),
  ('00000000-0000-0000-0000-000000000002', 'test_user_2', 'María García', 150),
  ('00000000-0000-0000-0000-000000000003', 'test_user_3', 'Carlos López', 75)
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- TEST ZONES (Sample geographic data)
-- =====================================================
-- Using real-world coordinates (examples from Buenos Aires, Argentina)
-- SRID 4326 = WGS84 (latitude/longitude)

-- Zone 1: Small square in Palermo
INSERT INTO public.zones (user_id, name, description, geometry, status) VALUES
(
  '00000000-0000-0000-0000-000000000001',
  'Zona Palermo Norte',
  'Mi primera conquista en Palermo',
  ST_GeomFromText('POLYGON((
    -58.4200 -34.5700,
    -58.4190 -34.5700,
    -58.4190 -34.5690,
    -58.4200 -34.5690,
    -58.4200 -34.5700
  ))', 4326),
  'active'
);

-- Zone 2: Medium rectangle in Recoleta
INSERT INTO public.zones (user_id, name, description, geometry, status) VALUES
(
  '00000000-0000-0000-0000-000000000002',
  'Zona Recoleta',
  'Territorio conquistado cerca del cementerio',
  ST_GeomFromText('POLYGON((
    -58.3930 -34.5880,
    -58.3910 -34.5880,
    -58.3910 -34.5860,
    -58.3930 -34.5860,
    -58.3930 -34.5880
  ))', 4326),
  'active'
);

-- Zone 3: Large area in Puerto Madero
INSERT INTO public.zones (user_id, name, description, geometry, status) VALUES
(
  '00000000-0000-0000-0000-000000000003',
  'Zona Puerto Madero',
  'Amplio territorio junto al río',
  ST_GeomFromText('POLYGON((
    -58.3650 -34.6050,
    -58.3600 -34.6050,
    -58.3600 -34.6000,
    -58.3650 -34.6000,
    -58.3650 -34.6050
  ))', 4326),
  'active'
);

-- Zone 4: Disputed zone (example)
INSERT INTO public.zones (user_id, name, description, geometry, status, disputed_by, dispute_started_at) VALUES
(
  '00000000-0000-0000-0000-000000000001',
  'Zona en Disputa',
  'Esta zona está siendo disputada',
  ST_GeomFromText('POLYGON((
    -58.4100 -34.5800,
    -58.4080 -34.5800,
    -58.4080 -34.5780,
    -58.4100 -34.5780,
    -58.4100 -34.5800
  ))', 4326),
  'disputed',
  '00000000-0000-0000-0000-000000000002',
  NOW() - INTERVAL '2 hours'
);

-- =====================================================
-- UPDATE USER STATS
-- =====================================================
-- Calculate total conquered area for each user

UPDATE public.users u
SET total_area_conquered = (
  SELECT COALESCE(SUM(area_sqm), 0)
  FROM public.zones z
  WHERE z.user_id = u.id AND z.status = 'active'
);

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================
-- Run these to verify seed data was inserted correctly:

-- 1. Count users
-- SELECT COUNT(*) AS total_users FROM public.users;

-- 2. Count zones
-- SELECT COUNT(*) AS total_zones FROM public.zones;

-- 3. View all zones with calculated areas
-- SELECT 
--   id,
--   name,
--   user_id,
--   status,
--   area_sqm,
--   ST_AsText(geometry) AS geometry_wkt
-- FROM public.zones;

-- 4. Test centroid dispute detection
-- SELECT 
--   z1.name AS zona_existente,
--   z2.name AS zona_retadora,
--   check_zone_dispute(z2.geometry, z1.id) AS seria_disputada
-- FROM public.zones z1
-- CROSS JOIN public.zones z2
-- WHERE z1.id != z2.id
-- LIMIT 10;

-- =====================================================
-- CLEANUP (Optional)
-- =====================================================
-- Use this to remove all test data:

-- DELETE FROM public.zones;
-- DELETE FROM public.users WHERE username LIKE 'test_user_%';

-- =====================================================
-- END OF SEED DATA
-- =====================================================
