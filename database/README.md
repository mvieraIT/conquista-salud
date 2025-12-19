# Conquista Salud - Database Documentation

## 📐 Schema Overview

The database uses **PostgreSQL** with **PostGIS** extension for geospatial operations. All spatial data uses **SRID 4326** (WGS84 - standard latitude/longitude).

## 🗄️ Tables

### `public.users`
Extends Supabase `auth.users` with gamification profile data.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key, references `auth.users(id)` |
| `username` | TEXT | Unique username |
| `full_name` | TEXT | User's full name |
| `avatar_url` | TEXT | Profile picture URL |
| `total_area_conquered` | DECIMAL | Total area in m² (auto-calculated) |
| `ranking_points` | INTEGER | Gamification points |
| `created_at` | TIMESTAMPTZ | Account creation timestamp |
| `updated_at` | TIMESTAMPTZ | Last update timestamp |

**Indexes:**
- `idx_users_username` - Fast username lookups
- `idx_users_ranking` - Leaderboard queries

---

### `public.zones`
Territorial zones with PostGIS geometry.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `user_id` | UUID | Owner (references `users.id`) |
| `name` | TEXT | Zone name |
| `description` | TEXT | Optional description |
| `geometry` | GEOMETRY(POLYGON, 4326) | PostGIS polygon |
| `area_sqm` | DECIMAL | Auto-calculated area in m² |
| `status` | TEXT | `active`, `disputed`, `conquered`, `abandoned` |
| `disputed_by` | UUID | User challenging this zone |
| `dispute_started_at` | TIMESTAMPTZ | When dispute began |
| `created_at` | TIMESTAMPTZ | Zone creation timestamp |
| `updated_at` | TIMESTAMPTZ | Last update timestamp |

**Spatial Index (CRITICAL):**
- `idx_zones_geometry` - **GIST index** for fast spatial queries

**Other Indexes:**
- `idx_zones_user_id` - User's zones
- `idx_zones_status` - Filter by status
- `idx_zones_created_at` - Recent zones

**Constraints:**
- `valid_geometry` - Ensures geometry is valid PostGIS polygon

---

## 🔐 Row Level Security (RLS)

### Users Table
- **SELECT**: All authenticated users can view all profiles
- **INSERT**: Users can only create their own profile
- **UPDATE**: Users can only update their own profile

### Zones Table
- **SELECT**: All authenticated users can view all zones (required for map and disputes)
- **INSERT**: Users can only create zones for themselves
- **UPDATE**: Users can only modify their own zones
- **DELETE**: Users can only delete their own zones

---

## 📐 Geospatial Functions

### `check_zone_dispute(retador_geometry, zona_existente_id)`
Implements the **Centroid Rule** for dispute detection.

**Logic:**
```sql
ST_Contains(retador_geometry, ST_Centroid(zona_existente.geometry))
```

**Returns:** `BOOLEAN`
- `true` if retador polygon contains the centroid of existing zone
- `false` otherwise

**Example:**
```sql
SELECT check_zone_dispute(
  ST_GeomFromText('POLYGON((0 0, 10 0, 10 10, 0 10, 0 0))', 4326),
  '123e4567-e89b-12d3-a456-426614174000'::UUID
);
```

---

### `get_disputed_zones(new_geometry, exclude_user_id)`
Returns all zones that would be disputed by a new geometry.

**Parameters:**
- `new_geometry` - The polygon to test
- `exclude_user_id` - Optional: exclude zones owned by this user

**Returns:** Table with columns:
- `zone_id` - UUID of disputed zone
- `zone_name` - Name of disputed zone
- `owner_id` - Owner's user ID

**Example:**
```sql
SELECT * FROM get_disputed_zones(
  ST_GeomFromText('POLYGON((-58.42 -34.57, -58.41 -34.57, -58.41 -34.56, -58.42 -34.56, -58.42 -34.57))', 4326),
  '123e4567-e89b-12d3-a456-426614174000'::UUID
);
```

---

## 🚀 Setup Instructions

### 1. Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Wait for provisioning (~2 minutes)

### 2. Enable PostGIS
PostGIS is usually enabled by default in Supabase. Verify by running:
```sql
SELECT PostGIS_version();
```

If not enabled, run:
```sql
CREATE EXTENSION IF NOT EXISTS postgis;
```

### 3. Run Schema Script
1. Open **SQL Editor** in Supabase dashboard
2. Copy contents of `schema.sql`
3. Click **Run**
4. Verify no errors

### 4. (Optional) Load Seed Data
For testing only:
1. Edit `seed.sql` and replace test UUIDs with real user IDs from `auth.users`
2. Run `seed.sql` in SQL Editor

### 5. Get API Credentials
1. Go to **Settings** > **API**
2. Copy:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon public key**
3. Add to `app/.env`:
   ```
   EXPO_PUBLIC_SUPABASE_URL=https://xxxxx.supabase.co
   EXPO_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
   ```

---

## 🧪 Testing Queries

### Verify Setup
```sql
-- Check PostGIS version
SELECT PostGIS_version();

-- List tables
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public';

-- Verify GIST index exists
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename = 'zones' AND indexdef LIKE '%USING gist%';

-- Check RLS is enabled
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public';
```

### Test Centroid Rule
```sql
-- Create two test geometries
WITH test_data AS (
  SELECT 
    ST_GeomFromText('POLYGON((0 0, 10 0, 10 10, 0 10, 0 0))', 4326) AS big_zone,
    ST_GeomFromText('POLYGON((4 4, 6 4, 6 6, 4 6, 4 4))', 4326) AS small_zone
)
SELECT 
  ST_Contains(big_zone, ST_Centroid(small_zone)) AS contains_centroid,
  ST_Area(big_zone::geography) AS big_area_sqm,
  ST_Area(small_zone::geography) AS small_area_sqm
FROM test_data;
```

---

## 📊 Common Queries

### Get user's zones with area
```sql
SELECT 
  id,
  name,
  area_sqm,
  status,
  created_at
FROM public.zones
WHERE user_id = 'your-user-id'
ORDER BY created_at DESC;
```

### Find zones near a point
```sql
SELECT 
  id,
  name,
  ST_Distance(
    geometry::geography,
    ST_SetSRID(ST_MakePoint(-58.42, -34.57), 4326)::geography
  ) AS distance_meters
FROM public.zones
WHERE ST_DWithin(
  geometry::geography,
  ST_SetSRID(ST_MakePoint(-58.42, -34.57), 4326)::geography,
  1000  -- 1km radius
)
ORDER BY distance_meters;
```

### Leaderboard
```sql
SELECT 
  username,
  full_name,
  ranking_points,
  total_area_conquered,
  RANK() OVER (ORDER BY ranking_points DESC) AS position
FROM public.users
ORDER BY ranking_points DESC
LIMIT 10;
```

---

## 🔄 Migrations

For future schema changes, create new SQL files:
```
database/
├── schema.sql          # Initial schema (Sprint 0)
├── seed.sql            # Test data
└── migrations/
    ├── 001_add_disputes_table.sql
    └── 002_add_achievements.sql
```

Run migrations in order through Supabase SQL Editor.

---

## 🆘 Troubleshooting

**Issue**: "PostGIS extension not found"
- **Solution**: Run `CREATE EXTENSION postgis;` with superuser permissions

**Issue**: "RLS policy prevents INSERT"
- **Solution**: Verify `auth.uid()` matches `user_id` in your INSERT statement

**Issue**: "Invalid geometry"
- **Solution**: Polygons must close (first point = last point). Use `ST_IsValid()` to check.

**Issue**: "GIST index not being used"
- **Solution**: Run `ANALYZE zones;` to update statistics

---

## 📚 References

- [PostGIS Documentation](https://postgis.net/docs/)
- [Supabase RLS Guide](https://supabase.com/docs/guides/auth/row-level-security)
- [WGS84 (SRID 4326)](https://spatialreference.org/ref/epsg/wgs-84/)
